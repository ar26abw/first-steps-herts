// topic: a topic_id, or null for all posts. need and town: a label_id or null.
const state = { db: null, topic: 'start', need: null, town: null };
const SITE_NAME = 'First Steps Herts';

function rowsToObjects(result) {
  if (!result || !result[0]) return [];
  const { columns, values } = result[0];
  return values.map((row) => {
    const obj = {};
    columns.forEach((col, idx) => { obj[col] = row[idx]; });
    return obj;
  });
}

// Pulls the first <img src="..."> out of a post's raw content, if any,
// so cards get a photo without needing to render the full WordPress markup.
function firstImageSrc(html) {
  if (!html) return null;
  const match = html.match(/<img\b[^>]*\bsrc="([^"]+)"/i);
  return match ? match[1] : null;
}

function query(sql, params = []) {
  return rowsToObjects(state.db.exec(sql, params));
}

// A card is one post, or one place with several posts inside. Each filter
// that is set must match a post in the card, so "Walks & parks" + "Free" +
// "Hatfield" narrows the list three times.
function buildWhere({ topic, need, town }) {
  const clauses = ['1 = 1'];
  const params = [];
  const addFilter = (table, column, value) => {
    clauses.push(`c.card_id IN (
      SELECT m.card_id FROM card_posts m
      JOIN ${table} x ON x.site_id = m.site_id AND x.post_id = m.post_id
      WHERE x.${column} = ?
    )`);
    params.push(value);
  };
  if (topic) addFilter('post_topics', 'topic_id', topic);
  if (need) addFilter('post_labels', 'label_id', need);
  if (town) addFilter('post_labels', 'label_id', town);
  return { where: clauses.join(' AND '), params };
}

function countCards(choice) {
  const { where, params } = buildWhere(choice);
  return query(`SELECT COUNT(DISTINCT c.card_id) AS n FROM card_posts c WHERE ${where}`, params)[0].n;
}

function findCards(choice) {
  const { where, params } = buildWhere(choice);
  return query(`
    SELECT c.card_id, c.place_id, pl.name AS place_name, pl.summary, pl.photo, pl.credit,
      p.title, p.date, p.excerpt, p.content, p.link, s.title AS site_title,
      (SELECT GROUP_CONCAT(name, '|') FROM (
        SELECT DISTINCT l.name, l.kind, l.sort_order FROM card_posts m
        JOIN post_labels x ON x.site_id = m.site_id AND x.post_id = m.post_id
        JOIN labels l ON l.label_id = x.label_id
        WHERE m.card_id = c.card_id
        ORDER BY l.kind, l.sort_order
      )) AS labels,
      (SELECT GROUP_CONCAT(DISTINCT x.topic_id) FROM card_posts m
        JOIN post_topics x ON x.site_id = m.site_id AND x.post_id = m.post_id
        WHERE m.card_id = c.card_id) AS topics
    FROM card_posts c
    JOIN posts p ON p.site_id = c.site_id AND p.id = c.post_id
    JOIN sites s ON s.site_id = p.site_id
    LEFT JOIN places pl ON pl.place_id = c.place_id
    LEFT JOIN post_topics o
      ON o.site_id = c.site_id AND o.post_id = c.post_id AND o.topic_id = ?
    WHERE ${where}
    GROUP BY c.card_id
    ORDER BY COALESCE(MIN(o.position), 999), c.place_id IS NULL, pl.sort_order, p.date DESC
  `, [choice.topic, ...params]);
}

function findGuides(placeId) {
  return query(`
    SELECT pp.own_card, p.site_id || '/' || p.id AS post_key,
      p.title, p.date, p.excerpt, p.content, p.link, s.title AS site_title
    FROM post_places pp
    JOIN posts p ON p.site_id = pp.site_id AND p.id = pp.post_id
    JOIN sites s ON s.site_id = p.site_id
    WHERE pp.place_id = ? AND p.isPublic = 1
    ORDER BY pp.own_card, pp.position
  `, [placeId]);
}

// What we know about one card. A fact with no answer is one no post gives.
function findFacts(cardId) {
  const facts = {};
  query('SELECT kind, answer FROM facts WHERE card_id = ?', [cardId])
    .forEach((fact) => { facts[fact.kind] = fact.answer; });
  const towns = query(`
    SELECT DISTINCT l.name, l.sort_order FROM card_posts c
    JOIN post_labels x ON x.site_id = c.site_id AND x.post_id = c.post_id
    JOIN labels l ON l.label_id = x.label_id AND l.kind = 'town'
    WHERE c.card_id = ? ORDER BY l.sort_order
  `, [cardId]).map((town) => town.name);
  // The town is only worth asking about for something he would travel to.
  if (towns.length) facts.town = towns.join(', ');
  else if (facts.travel === null) facts.town = null;
  return facts;
}

// Other cards about the same place, then those sharing the most topics, with
// the same town deciding between equals. "Start here" and "Places" are left
// out, because they say nothing about what an activity is like.
function findRelated(cardId) {
  return query(`
    WITH card_topics AS (
      SELECT DISTINCT c.card_id, x.topic_id FROM card_posts c
      JOIN post_topics x ON x.site_id = c.site_id AND x.post_id = c.post_id
      WHERE x.topic_id NOT IN ('start', 'places')
    ), card_towns AS (
      SELECT DISTINCT c.card_id, x.label_id FROM card_posts c
      JOIN post_labels x ON x.site_id = c.site_id AND x.post_id = c.post_id
      JOIN labels l ON l.label_id = x.label_id AND l.kind = 'town'
    ), card_places AS (
      SELECT DISTINCT c.card_id, x.place_id FROM card_posts c
      JOIN post_places x ON x.site_id = c.site_id AND x.post_id = c.post_id
    ), points AS (
      SELECT b.card_id, 5 AS n FROM card_places a JOIN card_places b USING (place_id) WHERE a.card_id = $id
      UNION ALL
      SELECT b.card_id, 2 FROM card_topics a JOIN card_topics b USING (topic_id) WHERE a.card_id = $id
      UNION ALL
      SELECT b.card_id, 1 FROM card_towns a JOIN card_towns b USING (label_id) WHERE a.card_id = $id
    )
    SELECT c.card_id, COALESCE(pl.name, p.title) AS name
    FROM points
    JOIN card_posts c ON c.card_id = points.card_id
    JOIN posts p ON p.site_id = c.site_id AND p.id = c.post_id
    LEFT JOIN places pl ON pl.place_id = c.place_id
    WHERE c.card_id <> $id AND EXISTS (
      SELECT 1 FROM card_topics a JOIN card_topics b USING (topic_id)
      WHERE a.card_id = $id AND b.card_id = c.card_id)
    GROUP BY c.card_id
    ORDER BY SUM(points.n) * 1.0 / COUNT(DISTINCT c.post_id) DESC, p.date DESC, c.card_id
    LIMIT 3
  `, { $id: cardId });
}

// "Start here" is a short list, so filtering it would leave almost nothing.
// Choosing a filter there searches every post instead.
function withFilter(kind, value) {
  const topic = state.topic === 'start' ? null : state.topic;
  return { topic, need: state.need, town: state.town, [kind]: value };
}

function choose(choice) {
  const newTopic = choice.topic !== undefined && choice.topic !== state.topic;
  Object.assign(state, choice);
  render();
  if (newTopic) window.scrollTo(0, 0);
}

function icon(name) {
  return `<svg class="icon" aria-hidden="true"><use href="#icon-${Loader.escapeHtml(name)}" /></svg>`;
}

function renderTopics() {
  const topics = query('SELECT topic_id, name FROM topics WHERE in_menu = 1 ORDER BY sort_order');
  topics.push({ topic_id: null, name: 'Everything' });
  document.getElementById('topics').innerHTML = topics.map((t) => {
    const count = countCards(topicChoice(t.topic_id));
    const active = state.topic === t.topic_id;
    return `<button type="button" class="topic ${active ? 'active' : ''}" aria-pressed="${active}"
      data-key="topic:${t.topic_id || ''}" ${count === 0 && !active ? 'disabled' : ''}>
      ${icon(t.topic_id || 'everything')} ${Loader.escapeHtml(t.name)}
      <span class="count">${count}</span>
    </button>`;
  }).join('');
}

// Filters stay on when the topic changes, except on "Start here".
function topicChoice(topic) {
  return topic === 'start'
    ? { topic, need: null, town: null }
    : { topic, need: state.need, town: state.town };
}

// Three yes-or-no filters, then one list of towns.
function renderFilters() {
  const labels = (kind) => query(
    'SELECT label_id, name FROM labels WHERE kind = ? ORDER BY sort_order', [kind]
  ).map((l) => ({ ...l, count: countCards(withFilter(kind, l.label_id)), active: state[kind] === l.label_id }));

  document.getElementById('filters').innerHTML = `
    ${labels('need').map((l) => `<button type="button" class="filter ${l.active ? 'active' : ''}"
      aria-pressed="${l.active}" data-key="need:${l.label_id}" data-count="${l.count}"
      ${l.count === 0 && !l.active ? 'disabled' : ''}>${Loader.escapeHtml(l.name)}</button>`).join('')}
    <select class="town ${state.town ? 'active' : ''}" data-key="town:" aria-label="Where">
      <option value="">Any town</option>
      ${labels('town').map((l) => `<option value="${l.label_id}" ${l.active ? 'selected' : ''}
        ${l.count === 0 && !l.active ? 'disabled' : ''}>${Loader.escapeHtml(l.name)} (${l.count})</option>`).join('')}
    </select>
    ${state.need || state.town ? '<button type="button" class="link-button" data-key="clear:">Clear filters</button>' : ''}
  `;
}

function renderHead(count) {
  const onStart = state.topic === 'start';
  document.body.classList.toggle('on-start', onStart);
  if (onStart) {
    document.getElementById('results-head').innerHTML = `
      <div class="welcome">
        <svg class="trail" viewBox="0 0 350 190" aria-hidden="true">
          <use href="#print" x="-10" y="-21" width="20" height="40" transform="translate(16 139) rotate(48)" />
          <use href="#print" x="-10" y="-21" width="20" height="40" transform="translate(68 136) rotate(65)" />
          <use href="#print" x="-10" y="-21" width="20" height="40" transform="translate(94 94) rotate(62)" />
          <use href="#print" x="-10" y="-21" width="20" height="40" transform="translate(138 110) rotate(90)" />
          <use href="#print" x="-10" y="-21" width="20" height="40" transform="translate(174 82) rotate(83)" />
          <use href="#print" x="-10" y="-21" width="20" height="40" transform="translate(212 108) rotate(94)" />
          <use href="#print" x="-10" y="-21" width="20" height="40" transform="translate(246 76) rotate(68)" />
          <use href="#print" x="-10" y="-21" width="20" height="40" transform="translate(293 85) rotate(69)" />
          <use href="#print" x="-10" y="-21" width="20" height="40" transform="translate(317 39) rotate(48)" />
        </svg>
        <h1>Exploring Hatfield?</h1>
        <p>Find something active to do this week, even if you're a beginner, on a budget or going alone.</p>
      </div>
    `;
    return;
  }
  const topic = state.topic
    ? query('SELECT name, description FROM topics WHERE topic_id = ?', [state.topic])[0]
    : { name: 'Everything', description: 'All the places and activities on this site.' };
  document.getElementById('results-head').innerHTML = `
    <h1>${Loader.escapeHtml(topic.name)}</h1>
    <p>${Loader.escapeHtml(topic.description)} ${count} to choose from.</p>
  `;
}

function renderSupport() {
  document.getElementById('support').innerHTML = query(
    'SELECT topic_id, name FROM topics WHERE in_menu = 0 ORDER BY sort_order'
  ).map((t) => `<button type="button" class="link-button"
    data-key="support:${Loader.escapeHtml(t.topic_id)}">${Loader.escapeHtml(t.name)}</button>`).join(' ');
}

// A post whose text we changed starts with a note, which we show in full.
function splitNote(content) {
  const match = (content || '').match(/^\s*<p class="site-note">(.*?)<\/p>/s);
  return {
    note: match ? toText(match[1]) : '',
    rest: match ? content.slice(match[0].length) : content,
  };
}

function toText(html) {
  return (html || '').replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim();
}

function describe(row, content) {
  if (row.excerpt && row.excerpt.trim()) return row.excerpt;
  // A heading at the very top only repeats the title, so start after it.
  const text = toText((content || '')
    .replace(/<!--.*?-->/gs, '')
    .replace(/^\s*(<h\d[^>]*>.*?<\/h\d>|<p[^>]*>\s*<strong>[^<]*<\/strong>\s*<br ?\/?>)/s, ''));
  // Stop at the last whole word, so a card never ends in half a word.
  return text.length <= 160 ? text : `${text.slice(0, 160).replace(/[.,;:]?\s+\S*$/, '')}…`;
}

function sourceLine(row) {
  return `<p class="source">From ${Loader.escapeHtml(row.site_title)}, ${Loader.escapeHtml(Loader.formatDate(row.date))}</p>`;
}

// "Free" stands out. The other facts are plain words, not a row of badges.
function factsHtml(labels) {
  const names = labels ? labels.split('|') : [];
  const rest = names.filter((name) => name !== 'Free');
  if (!names.length) return '';
  return `<p class="facts">${names.includes('Free') ? '<b>Free</b> ' : ''}${Loader.escapeHtml(rest.join(', '))}</p>`;
}

// Cards without a photo get the icon of the topic that describes them best.
function thumbHtml(image, topics) {
  if (image) return `<img class="thumb" src="${Loader.escapeHtml(image)}" alt="" loading="lazy" />`;
  const mine = (topics || '').split(',');
  const best = ['support', 'walks', 'gyms', 'sport', 'people', 'free'].find((t) => mine.includes(t)) || 'free';
  return `<div class="thumb ${best}">${icon(best)}</div>`;
}

// Each card has its own address, such as #site3/472 or #place:stanborough, so
// it can be shared, opened in a new tab and reached with the Back button.
function cardLink(cardId, name, className = '') {
  return `<a class="${className}" href="#${Loader.escapeHtml(cardId)}">${Loader.escapeHtml(name)}</a>`;
}

function postCard(row, first) {
  return `<article class="card ${first ? 'first' : ''}">
    ${thumbHtml(firstImageSrc(row.content), row.topics)}
    <div>
      ${first ? '<p>If you only try one thing this week, try this:</p>' : ''}
      <h2>${cardLink(row.card_id, row.title || '(untitled)', 'open-card')}</h2>
      ${factsHtml(row.labels)}
      <p class="about">${Loader.escapeHtml(describe(row, row.content))}</p>
      ${sourceLine(row)}
      <p class="more">See the details</p>
    </div>
  </article>`;
}

function placeCard(row) {
  const inside = findGuides(row.place_id).filter((g) => !g.own_card);
  return `<article class="card">
    ${thumbHtml(row.photo, row.topics)}
    <div>
      <h2>${cardLink(row.card_id, row.place_name, 'open-card')}</h2>
      ${factsHtml(row.labels)}
      <p class="about">${Loader.escapeHtml(row.summary)}</p>
      <p class="more">See ${inside.length} guides</p>
    </div>
  </article>`;
}

const FACTS = [
  ['cost', 'Cost', 'what it costs'],
  ['town', 'Where', 'which town it is in'],
  ['travel', 'Getting there', 'how to get there'],
  ['beginner', 'For beginners', 'if it suits beginners'],
  ['alone', 'Going alone', 'if you can go alone'],
];

function joinWords(words) {
  return words.length < 2 ? words.join('') : `${words.slice(0, -1).join(', ')} or ${words[words.length - 1]}`;
}

// What he asks first. Everything we do not know goes in one line, so the
// warning is read once instead of five times.
function keyFactsHtml(cardId) {
  const facts = findFacts(cardId);
  const known = FACTS.filter(([kind]) => facts[kind]);
  const unknown = FACTS.filter(([kind]) => facts[kind] === null);
  if (!known.length && !unknown.length) return '';
  const who = cardId.startsWith('place:') ? 'Our guides do' : 'This post does';
  return `<div class="key-facts">
    ${known.length ? `<dl>${known.map(([kind, name]) => `<div><dt>${name}</dt>
      <dd>${Loader.escapeHtml(facts[kind]).replace(/^Free\b/, '<b>Free</b>')}</dd></div>`).join('')}</dl>` : ''}
    ${unknown.length ? `<p class="unknown"><strong>Check before you go.</strong> ${who} not say
      ${joinWords(unknown.map(([, , question]) => question))}.</p>` : ''}
  </div>`;
}

function fullPostHtml(row, level) {
  const { note, rest } = splitNote(row.content);
  return {
    note: note ? `<p class="site-note">${Loader.escapeHtml(note)}</p>` : '',
    post: `<div class="post">${cleanPost(rest, level)}</div>
      ${/^https?:/.test(row.link || '') ? `<p class="source"><a href="${Loader.escapeHtml(row.link)}"
        target="_blank" rel="noopener">Original post on ${Loader.escapeHtml(row.site_title)}</a> (opens a new tab)</p>` : ''}`,
  };
}

function guideHtml(guide, openKey) {
  const { rest } = splitNote(guide.content);
  const { note, post } = fullPostHtml(guide, 5);
  return `<li>
    <h4>${Loader.escapeHtml(guide.title)}</h4>
    ${sourceLine(guide)}
    ${note}
    <p>${Loader.escapeHtml(describe(guide, rest))}</p>
    <details ${guide.post_key === openKey ? 'open' : ''}>
      <summary>Read this guide<span class="hidden">: ${Loader.escapeHtml(guide.title)}</span></summary>
      ${post}
    </details>
  </li>`;
}

function relatedHtml(cardId) {
  const related = findRelated(cardId);
  if (!related.length) return '';
  return `<h3>You might also like</h3>
    <ul class="related">${related.map((card) => `<li>${cardLink(card.card_id, card.name)}</li>`).join('')}</ul>`;
}

function placeBody(place, openKey) {
  const guides = findGuides(place.place_id);
  const inside = guides.filter((g) => !g.own_card);
  const shared = guides.filter((g) => g.own_card);
  return `
    ${place.credit ? `<p class="source">Photo: ${Loader.escapeHtml(place.credit)}</p>` : ''}
    <h2 id="window-name" tabindex="-1">${Loader.escapeHtml(place.place_name)}</h2>
    <p>${Loader.escapeHtml(place.summary)}</p>
    ${keyFactsHtml(place.card_id)}
    <h3>${inside.length} guides to this place</h3>
    <ul class="guides">${inside.map((g) => guideHtml(g, openKey)).join('')}</ul>
    ${shared.length ? `<h3>Also covered in</h3>
      <ul class="related">${shared.map((g) => `<li>${cardLink(g.post_key, g.title)}</li>`).join('')}</ul>` : ''}
  `;
}

function postBody(row) {
  const { note, post } = fullPostHtml(row, 3);
  return `
    <h2 id="window-name" tabindex="-1">${Loader.escapeHtml(row.title)}</h2>
    ${sourceLine(row)}
    ${keyFactsHtml(row.card_id)}
    ${note}
    ${post}
  `;
}

// An address can name a card, or a guide that now lives inside a place.
function findCardId(key) {
  const match = query(
    "SELECT card_id FROM card_posts WHERE card_id = ? OR site_id || '/' || post_id = ? LIMIT 1", [key, key]
  )[0];
  return match ? match.card_id : null;
}

function showCard(key) {
  const cardId = findCardId(key);
  if (!cardId) return false;
  const row = findCards({ topic: null, need: null, town: null }).find((card) => card.card_id === cardId);
  const box = document.getElementById('card-window');
  const photo = row.place_id ? row.photo : null;
  box.classList.toggle('no-photo', !photo);
  box.innerHTML = `
    <div class="close-row">
      <button type="button" class="close" data-key="copy:">Copy link</button>
      <button type="button" class="close" data-key="close:">Close</button>
    </div>
    ${photo ? `<img class="hero" src="${Loader.escapeHtml(photo)}" alt="" />` : ''}
    <div class="window-body">
      ${row.place_id ? placeBody(row, key) : postBody(row)}
      ${relatedHtml(cardId)}
    </div>
  `;
  document.title = `${row.place_name || row.title} | ${SITE_NAME}`;
  if (!box.open) box.showModal();
  box.scrollTop = 0;
  const opened = box.querySelector('details[open]');
  if (opened) opened.parentElement.scrollIntoView();
  document.getElementById('window-name').focus({ preventScroll: true });
  return true;
}

function renderCards() {
  const rows = findCards(state);
  renderHead(rows.length);
  document.getElementById('content').innerHTML = rows
    .map((row) => (row.place_id ? placeCard(row) : postCard(row, state.topic === 'start' && row === rows[0]))).join('');
  renderFilterToggle(rows.length);
}

// On a phone the filters open in a sheet. The button says how many are on.
function renderFilterToggle(count) {
  const on = [state.need, state.town].filter(Boolean).length;
  const button = document.getElementById('filter-toggle');
  button.classList.toggle('on', on > 0);
  button.innerHTML = `${icon('filter')} Filter${on ? ` (${on})` : ''}`;
  document.getElementById('sheet-done').textContent = `Show ${count} ${count === 1 ? 'result' : 'results'}`;
}

function openSheet() {
  document.getElementById('sheet-body').append(document.getElementById('filters'));
  document.getElementById('sheet').showModal();
}

document.getElementById('sheet').addEventListener('close', () => {
  document.getElementById('filter-place').append(document.getElementById('filters'));
});

// Keeps the chosen topic in view when the row has to be swiped.
function showActiveTopic() {
  const row = document.getElementById('topics');
  const active = row.querySelector('.active');
  if (!active || row.scrollWidth <= row.clientWidth) return;
  row.scrollLeft = active.offsetLeft - row.offsetLeft - (row.clientWidth - active.offsetWidth) / 2;
}

function render() {
  // The buttons are redrawn, so put keyboard focus back where it was.
  const focused = document.activeElement && document.activeElement.dataset.key;
  renderTopics();
  renderFilters();
  renderCards();
  const again = focused && (document.querySelector(`[data-key="${focused}"]`)
    || document.querySelector('#sheet[open] #sheet-done')
    || document.querySelector('#topics .active'));
  if (again) again.focus({ preventScroll: true });
  showActiveTopic();
}

document.addEventListener('click', (event) => {
  // A click on the dark area around the window closes it.
  if (event.target.matches('dialog')) event.target.close();
  if (event.target.closest('#filter-toggle')) openSheet();
  const link = event.target.closest('a[href^="#"]');
  if (link && !event.ctrlKey && !event.metaKey && !event.shiftKey) {
    event.preventDefault();
    openAddress(link.getAttribute('href'));
  }
  if (event.target.id === 'sheet-done') document.getElementById('sheet').close();
  const button = event.target.closest('button[data-key]');
  if (!button) return;
  const [kind, value] = button.dataset.key.split(':');
  if (kind === 'topic') choose(topicChoice(value || null));
  if (kind === 'need') {
    choose(withFilter(kind, state[kind] === value ? null : value));
  }
  if (kind === 'close') document.getElementById('card-window').close();
  if (kind === 'copy') copyLink(button);
  if (kind === 'clear') choose({ need: null, town: null });
  if (kind === 'support') {
    choose({ topic: value, need: null, town: null });
  }
});

// The address decides what is open. history.state.depth counts the cards opened
// since the list, so closing goes straight back to it in one step.
function addressKey() {
  try {
    return decodeURIComponent(window.location.hash.slice(1));
  } catch (error) {
    return window.location.hash.slice(1);
  }
}

function openAddress(hash) {
  const depth = (window.history.state && window.history.state.depth) || 0;
  window.history.pushState({ depth: depth + 1 }, '', hash);
  followAddress();
}

function followAddress() {
  const key = addressKey();
  const box = document.getElementById('card-window');
  const statusEl = document.getElementById('status-line');
  if (key && showCard(key)) {
    statusEl.hidden = true;
    return;
  }
  if (key) {
    window.history.replaceState(null, '', window.location.pathname + window.location.search);
    statusEl.textContent = 'That link does not match anything on this site. It may have been removed. Here is everything else.';
    statusEl.hidden = false;
  }
  document.title = SITE_NAME;
  if (box.open) box.close();
}

// A shared link gets the list placed behind it, so Back and Close both have
// somewhere to go.
function openFirstAddress() {
  if (window.location.hash.length > 1 && !(window.history.state && window.history.state.depth)) {
    const { hash, pathname, search } = window.location;
    if (findCardId(addressKey())) {
      window.history.replaceState({ depth: 0 }, '', pathname + search);
      window.history.pushState({ depth: 1 }, '', hash);
    }
  }
  followAddress();
}

window.addEventListener('popstate', followAddress);

// Escape, the Close button and a click outside all end here.
document.getElementById('card-window').addEventListener('close', () => {
  const key = addressKey();
  document.title = SITE_NAME;
  if (key) {
    const depth = (window.history.state && window.history.state.depth) || 0;
    if (depth) window.history.go(-depth);
    else window.history.replaceState(null, '', window.location.pathname + window.location.search);
  }
  // After a shared link there was no card to return to, so find it in the list.
  if (document.activeElement === document.body && key) {
    const link = document.querySelector(`.open-card[href="#${CSS.escape(key)}"]`);
    if (link) link.focus();
  }
});

async function copyLink(button) {
  try {
    await navigator.clipboard.writeText(window.location.href);
    button.textContent = 'Link copied';
  } catch (error) {
    button.textContent = 'Copy it from the address bar';
  }
}

// A picture that is missing is left out, rather than shown as a broken one.
document.addEventListener('error', (event) => {
  if (event.target.matches && event.target.matches('.post img')) {
    (event.target.closest('figure') || event.target).remove();
  }
}, true);

document.addEventListener('change', (event) => {
  if (event.target.matches('.town')) choose(withFilter('town', event.target.value || null));
});

async function startApp() {
  const statusEl = document.getElementById('status-line');
  try {
    const { db, curation } = await Loader.initializeDatabase();
    state.db = db;

    // Visitors only see a message when something is wrong.
    if (curation.error) {
      statusEl.textContent = `Some of this page may be wrong, because curation.sql failed: ${curation.error}`;
      statusEl.classList.add('error');
    } else {
      statusEl.hidden = true;
    }

    renderSupport();
    render();
    openFirstAddress();
  } catch (error) {
    statusEl.textContent = `The activities could not load. Check your internet connection and reload the page. (${error.message})`;
    statusEl.hidden = false;
    statusEl.classList.add('error');
  }
}

startApp();

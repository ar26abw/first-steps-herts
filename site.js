// topic: a topic_id, or null for all posts. need and town: a label_id or null.
const state = { db: null, topic: 'start', need: null, town: null };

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
      p.title, p.date, p.excerpt, p.content, s.title AS site_title,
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
    SELECT pp.own_card, p.title, p.date, p.excerpt, p.content, s.title AS site_title
    FROM post_places pp
    JOIN posts p ON p.site_id = pp.site_id AND p.id = pp.post_id
    JOIN sites s ON s.site_id = p.site_id
    WHERE pp.place_id = ? AND p.isPublic = 1
    ORDER BY pp.own_card, pp.position
  `, [placeId]);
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
  const text = toText(content);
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

function postCard(row, first) {
  return `<article class="card ${first ? 'first' : ''}">
    ${thumbHtml(firstImageSrc(row.content), row.topics)}
    <div>
      ${first ? '<p>If you only try one thing this week, try this:</p>' : ''}
      <h2>${Loader.escapeHtml(row.title || '(untitled)')}</h2>
      ${factsHtml(row.labels)}
      <p class="about">${Loader.escapeHtml(describe(row, row.content))}</p>
      ${sourceLine(row)}
    </div>
  </article>`;
}

function placeCard(row) {
  const inside = findGuides(row.place_id).filter((g) => !g.own_card);
  return `<article class="card">
    ${thumbHtml(row.photo, row.topics)}
    <div>
      <h2><button type="button" class="open-place" aria-haspopup="dialog"
        data-key="place:${Loader.escapeHtml(row.place_id)}">${Loader.escapeHtml(row.place_name)}</button></h2>
      ${factsHtml(row.labels)}
      <p class="about">${Loader.escapeHtml(row.summary)}</p>
      <p class="more">See ${inside.length} guides</p>
    </div>
  </article>`;
}

function guideHtml(guide) {
  const { note, rest } = splitNote(guide.content);
  return `<li>
    <h4>${Loader.escapeHtml(guide.title)}</h4>
    ${sourceLine(guide)}
    ${note ? `<p class="site-note">${Loader.escapeHtml(note)}</p>` : ''}
    <p>${Loader.escapeHtml(describe(guide, rest))}</p>
  </li>`;
}

function openPlace(placeId) {
  const place = findCards({ topic: null, need: null, town: null })
    .find((card) => card.place_id === placeId);
  if (!place) return;
  const guides = findGuides(placeId);
  const inside = guides.filter((g) => !g.own_card);
  const shared = guides.filter((g) => g.own_card);
  const box = document.getElementById('place-window');
  box.classList.toggle('no-photo', !place.photo);
  box.innerHTML = `
    <div class="close-row"><button type="button" class="close" data-key="close:">Close</button></div>
    ${place.photo ? `<img class="hero" src="${Loader.escapeHtml(place.photo)}" alt="" />` : ''}
    <div class="window-body">
      ${place.credit ? `<p class="source">Photo: ${Loader.escapeHtml(place.credit)}</p>` : ''}
      <h2 id="place-name">${Loader.escapeHtml(place.place_name)}</h2>
      ${factsHtml(place.labels)}
      <p>${Loader.escapeHtml(place.summary)}</p>
      <h3>${inside.length} guides to this place</h3>
      <ul class="guides">${inside.map(guideHtml).join('')}</ul>
      ${shared.length ? `<p class="source">Also covered in: ${shared.map((g) => Loader.escapeHtml(g.title)).join('; ')}.</p>` : ''}
    </div>
  `;
  box.showModal();
  box.scrollTop = 0;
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
  if (event.target.id === 'sheet-done') document.getElementById('sheet').close();
  const button = event.target.closest('button[data-key]');
  if (!button) return;
  const [kind, value] = button.dataset.key.split(':');
  if (kind === 'topic') choose(topicChoice(value || null));
  if (kind === 'need') {
    choose(withFilter(kind, state[kind] === value ? null : value));
  }
  if (kind === 'place') openPlace(value);
  if (kind === 'close') document.getElementById('place-window').close();
  if (kind === 'clear') choose({ need: null, town: null });
  if (kind === 'support') {
    choose({ topic: value, need: null, town: null });
  }
});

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
  } catch (error) {
    statusEl.textContent = `The activities could not load. Check your internet connection and reload the page. (${error.message})`;
    statusEl.hidden = false;
    statusEl.classList.add('error');
  }
}

startApp();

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
      )) AS labels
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
  Object.assign(state, choice);
  render();
}

function choiceButton({ key, name, count, active, className }) {
  return `<button type="button" class="${className} ${active ? 'active' : ''}"
    data-key="${Loader.escapeHtml(key)}" aria-pressed="${active}"
    ${count === 0 && !active ? 'disabled' : ''}>${Loader.escapeHtml(name)} <span class="count">(${count})</span></button>`;
}

function renderTopics() {
  const topics = query('SELECT topic_id, name FROM topics WHERE in_menu = 1 ORDER BY sort_order');
  topics.push({ topic_id: null, name: 'Everything' });
  document.getElementById('topics').innerHTML = topics.map((t) => choiceButton({
    className: 'topic',
    key: `topic:${t.topic_id || ''}`,
    name: t.name,
    count: countCards(topicChoice(t.topic_id)),
    active: state.topic === t.topic_id,
  })).join('');
}

// Filters stay on when the topic changes, except on "Start here".
function topicChoice(topic) {
  return topic === 'start'
    ? { topic, need: null, town: null }
    : { topic, need: state.need, town: state.town };
}

function renderFilters() {
  const rows = [['need', 'Show only'], ['town', 'Where']];
  document.getElementById('filters').innerHTML = rows.map(([kind, heading]) => {
    const labels = query('SELECT label_id, name FROM labels WHERE kind = ? ORDER BY sort_order', [kind]);
    return `<div class="filter-group" role="group" aria-label="${heading}">
      <span class="filter-label">${heading}</span>
      ${labels.map((l) => choiceButton({
        key: `${kind}:${l.label_id}`,
        name: l.name,
        count: countCards(withFilter(kind, l.label_id)),
        active: state[kind] === l.label_id,
        className: 'filter',
      })).join('')}
    </div>`;
  }).join('');
}

function renderHead(count) {
  const topic = state.topic
    ? query('SELECT name, description FROM topics WHERE topic_id = ?', [state.topic])[0]
    : { name: 'Everything', description: '' };
  const chosen = [state.need, state.town].filter(Boolean)
    .map((id) => query('SELECT name FROM labels WHERE label_id = ?', [id])[0].name);
  document.getElementById('results-head').innerHTML = `
    <h2>${Loader.escapeHtml([topic.name, ...chosen].join(' + '))}</h2>
    <p>${Loader.escapeHtml(topic.description)} ${count} ${count === 1 ? 'result' : 'results'}.</p>
    ${chosen.length ? '<button type="button" class="link-button" data-key="clear:">Clear filters</button>' : ''}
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

function cardHtml({ image, labels, title, body, first }) {
  return `
    <article class="card ${image ? '' : 'note'} ${first ? 'first' : ''}">
      ${image ? `<img src="${Loader.escapeHtml(image)}" alt="" loading="lazy" />` : ''}
      ${first ? '<p>If you only try one thing this week, try this:</p>' : ''}
      <h2>${Loader.escapeHtml(title || '(untitled)')}</h2>
      ${factsHtml(labels)}
      ${body}
    </article>
  `;
}

function postCard(row, first) {
  return cardHtml({
    image: firstImageSrc(row.content),
    labels: row.labels,
    title: row.title,
    first,
    body: `<p>${Loader.escapeHtml(describe(row, row.content))}</p>${sourceLine(row)}`,
  });
}

function placeCard(row) {
  const inside = findGuides(row.place_id).filter((g) => !g.own_card);
  return cardHtml({
    image: row.photo,
    labels: row.labels,
    title: row.place_name,
    body: `
      <p>${Loader.escapeHtml(row.summary)}</p>
      <button type="button" class="main-button open-place" data-key="place:${Loader.escapeHtml(row.place_id)}"
        aria-haspopup="dialog" aria-label="See ${inside.length} guides to ${Loader.escapeHtml(row.place_name)}">See ${inside.length} guides</button>
      ${row.credit ? `<p class="source">Photo: ${Loader.escapeHtml(row.credit)}</p>` : ''}
    `,
  });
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
}

// On a phone the filters are behind a button, which says how many are on.
function renderFilterToggle() {
  const on = [state.need, state.town].filter(Boolean).length;
  const open = document.getElementById('filters').classList.contains('open');
  const button = document.getElementById('filter-toggle');
  button.setAttribute('aria-expanded', open);
  button.textContent = open ? 'Done' : `Filter${on ? ` (${on} on)` : ''}`;
}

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
  renderFilterToggle();
  const again = focused && (document.querySelector(`[data-key="${focused}"]`)
    || document.querySelector('#topics .active'));
  if (again) again.focus({ preventScroll: true });
  showActiveTopic();
}

document.addEventListener('click', (event) => {
  // A click on the dark area around the window closes it.
  if (event.target.id === 'place-window') event.target.close();
  if (event.target.id === 'filter-toggle') {
    document.getElementById('filters').classList.toggle('open');
    renderFilterToggle();
  }
  const button = event.target.closest('button[data-key]');
  if (!button) return;
  const [kind, value] = button.dataset.key.split(':');
  if (kind === 'topic') choose(topicChoice(value || null));
  if (kind === 'need' || kind === 'town') {
    choose(withFilter(kind, state[kind] === value ? null : value));
  }
  if (kind === 'place') openPlace(value);
  if (kind === 'close') document.getElementById('place-window').close();
  if (kind === 'clear') choose({ need: null, town: null });
  if (kind === 'support') {
    choose({ topic: value, need: null, town: null });
    document.getElementById('results-head').scrollIntoView();
  }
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

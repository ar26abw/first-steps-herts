// clean-post.js: shows an old blog post safely and in this site's own style.
//
// The posts come from five WordPress sites with their own colours, menus and
// leftovers. cleanPost() builds a new copy from a short list of allowed tags,
// so no old styling or script can come through. The author's words stay.

const ALLOWED_TAGS = ['p', 'ul', 'ol', 'li', 'strong', 'em', 'b', 'i', 'br', 'figure', 'figcaption', 'blockquote'];
const DROPPED_TAGS = ['script', 'style', 'iframe', 'object', 'embed', 'form', 'input', 'button', 'svg', 'noscript', 'template'];
const OLD_BLOGS = /(^|\.)(wordpress\.com|wpcomstaging\.com|activeheartz\.blog)$/;

function cleanPost(html, headingLevel) {
  // A parsed document runs no scripts and loads no pictures.
  const doc = new DOMParser().parseFromString(html || '', 'text/html');
  const copy = doc.createElement('div');
  copyChildren(doc.body, copy, doc, headingLevel);
  tidy(copy);
  return copy.innerHTML;
}

function copyChildren(from, to, doc, headingLevel) {
  from.childNodes.forEach((node) => {
    if (node.nodeType === Node.TEXT_NODE) {
      to.append(fixText(node.textContent));
      return;
    }
    if (node.nodeType !== Node.ELEMENT_NODE) return;
    const tag = node.localName;
    if (DROPPED_TAGS.includes(tag)) return;

    let made = null;
    if (/^h[1-6]$/.test(tag)) made = doc.createElement(`h${headingLevel + (tag > 'h3' ? 1 : 0)}`);
    else if (tag === 'a') made = copyLinkTag(node, doc);
    else if (tag === 'img') made = copyImage(node, doc);
    // An old button becomes a link on a line of its own.
    else if (node.classList.contains('wp-block-button')) made = doc.createElement('p');
    else if (ALLOWED_TAGS.includes(tag)) made = doc.createElement(tag);

    // Any other tag, such as a layout box, is dropped but its contents stay.
    copyChildren(node, made || to, doc, headingLevel);
    if (made) to.append(made);
  });
}

function copyLinkTag(node, doc) {
  let url;
  try {
    url = new URL(node.getAttribute('href'));
  } catch (error) {
    return null;
  }
  if (!['http:', 'https:', 'mailto:'].includes(url.protocol)) return null;
  url.searchParams.delete('utm_source');
  const link = doc.createElement('a');
  link.href = url.href;
  if (url.protocol !== 'mailto:') {
    link.target = '_blank';
    link.rel = 'noopener';
  }
  return link;
}

// Only pictures stored with this site. One with no description and no caption
// could show anywhere, so it is left out.
function copyImage(node, doc) {
  const src = node.getAttribute('src') || '';
  const alt = (node.getAttribute('alt') || '').trim();
  const figure = node.closest('figure');
  const caption = figure && figure.querySelector('figcaption');
  if (!/^site\d\/images\/[\w.-]+$/.test(src) || (!alt && !caption)) return null;
  const image = doc.createElement('img');
  image.setAttribute('src', src);
  image.setAttribute('alt', alt);
  image.setAttribute('loading', 'lazy');
  return image;
}

// Repairs damage from the export, not the author's wording: a broken
// apostrophe, and labels that lost the space after them ("LocationHatfield").
function fixText(text) {
  return text
    .replace(/â€™/g, '’')
    .replace(/(^|[.\s])(Location|Opening hours|Opening and access|Membership)(?=[A-Z])/g,
      (all, before, label) => `${before}${before === '.' ? ' ' : ''}${label}: `);
}

function tidy(copy) {
  const text = (el) => el.textContent.replace(/\s+/g, ' ').trim();

  // A line holding only links back to an old blog was its menu.
  copy.querySelectorAll('p, li').forEach((block) => {
    const links = [...block.querySelectorAll('a')];
    const words = links.map(text).join('').replace(/\s/g, '');
    if (links.length && links.every((link) => OLD_BLOGS.test(link.hostname))
      && text(block).replace(/\s/g, '') === words) block.remove();
  });

  copy.querySelectorAll('a').forEach((link) => {
    const host = link.hostname.replace(/^www\./, '');
    const block = link.closest('p, li');
    const alone = block && text(block) === text(link);
    // Links left behind when text was pasted from an AI chat: a picture search,
    // the site's short name after a sentence, or a bare address on its own line.
    const leftover = host === 'images.openai.com'
      || (link.protocol !== 'mailto:' && text(link) === host.split('.')[0])
      || (alone && text(link) === host);
    if (leftover) link.remove();
    // Inside a sentence, the words stay but no longer lead to the old blog.
    else if (OLD_BLOGS.test(host)) link.replaceWith(...link.childNodes);
  });

  // "Website: Name. name.co.uk+1" keeps only the working link.
  copy.querySelectorAll('li').forEach((item) => {
    const link = item.querySelector('a');
    if (link && /^Website:/.test(text(item))) while (link.nextSibling) link.nextSibling.remove();
  });

  // Small capitals such as "ABOUT THE VENUE" sat above a heading as decoration.
  copy.querySelectorAll('p').forEach((p) => {
    if (/^[A-Z' ]{6,40}$/.test(text(p))) p.remove();
  });
  copy.querySelectorAll('h3, h4, h5, h6').forEach((heading) => {
    if (text(heading) === 'Related posts') heading.remove();
  });

  // Empty boxes, working from the inside out.
  [...copy.querySelectorAll('*')].reverse().forEach((el) => {
    if (!['br', 'img'].includes(el.localName) && !text(el) && !el.querySelector('img')) el.remove();
  });

  // A heading at the very top repeats the title above it, unless it starts a
  // numbered list of places.
  const first = copy.firstElementChild;
  if (first && /^h\d$/.test(first.localName) && !/^\d/.test(text(first))) first.remove();
}

// A one-line way to make elements: h('button.quiet', { onclick }, 'Undo').

/** `tag` may carry classes. `props` are set as properties, except data and aria names, `style` and `role`. */
export function h(tag, props, ...children) {
  const [name, ...classes] = tag.split('.');
  const element = document.createElement(name);
  if (classes.length) element.className = classes.join(' ');
  for (const [key, value] of Object.entries(props ?? {})) {
    if (value === undefined || value === null || value === false) continue;
    if (key === 'class') element.className += ` ${value}`;
    else if (key === 'style') for (const [name, v] of Object.entries(value)) element.style.setProperty(name, v);
    else if (key === 'role' || key.startsWith('aria-') || key.startsWith('data-')) element.setAttribute(key, value);
    else element[key] = value;
  }
  element.append(...children.flat(Infinity).filter((child) => child !== null && child !== undefined && child !== false));
  return element;
}

/** An Arabic word inside English: its own face, size and direction. */
export const ar = (text, size = '') => h(`span.ar${size ? `.${size}` : ''}`, { lang: 'ar', dir: 'rtl' }, text);

export const $ = (selector, root = document) => root.querySelector(selector);

const path = require('node:path');

// Resolve only the file portion. Fragment targets inside a page are a separate check.
function localLink(root, source, href) {
  const link = href.trim();
  if (/^(?:[a-z][a-z0-9+.-]*:|\/\/|#|\?|$)/i.test(link) ||
      link.includes('${') || link.includes('}}')) return null;
  const [pathname] = link.split(/[?#]/, 1);
  let file;
  try {
    file = decodeURIComponent(pathname);
  } catch {
    return false;
  }
  const target = file.startsWith('/') ? path.join(root, file) : path.resolve(path.dirname(source), file);
  const rel = path.relative(root, target);
  if (rel === '..' || rel.startsWith('..' + path.sep) || path.isAbsolute(rel)) return false;
  return target;
}

module.exports = { localLink };

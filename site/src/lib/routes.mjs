// One mapping from a repository file to its URL on the site, used by the link rewriter and the pages.
// Markdown under docs/lean and skills/ has a page here; any other repository file links to GitHub.
export const REPO_BLOB = 'https://github.com/Nobregaigor/math-skills/blob/main/';
export const BASE = '/math-skills/';

/** @param {string} repoPath path relative to the repository root, e.g. "skills/math-prove/SKILL.md" */
export function routeFor(repoPath) {
  let m;
  if (repoPath === 'docs/lean/README.md') return BASE + 'learn/';
  if ((m = /^docs\/lean\/([^/]+)\.md$/.exec(repoPath))) return `${BASE}learn/${m[1]}/`;
  if ((m = /^skills\/([^/]+)\/SKILL\.md$/.exec(repoPath))) return `${BASE}skills/${m[1]}/`;
  if ((m = /^skills\/(.+)\.md$/.exec(repoPath))) return `${BASE}skills/${m[1]}/`;
  return REPO_BLOB + repoPath;
}

/** Content-collection id -> URL. */
export const learnUrl = (id) => (id === 'README' ? BASE + 'learn/' : `${BASE}learn/${id}/`);
export const skillUrl = (id) => routeFor(`skills/${id}.md`);

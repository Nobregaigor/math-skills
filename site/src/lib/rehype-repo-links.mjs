import path from 'node:path';
import { visit } from 'unist-util-visit';
import { routeFor } from './routes.mjs';

// Rewrites relative links in repository markdown to the page that renders the target,
// or to GitHub for files the site does not render. Anchors are kept.
export default function rehypeRepoLinks({ repoRoot }) {
  return (tree, file) => {
    const from = file.path || file.history?.[0];
    if (!from || !from.startsWith(repoRoot)) return;
    visit(tree, 'element', (node) => {
      if (node.tagName !== 'a') return;
      const href = node.properties?.href;
      if (typeof href !== 'string' || /^([a-z]+:|#|\/)/i.test(href)) return;
      const [target, hash] = href.split('#');
      if (!target) return;
      const repoPath = path.relative(repoRoot, path.resolve(path.dirname(from), decodeURI(target))).split(path.sep).join('/');
      node.properties.href = routeFor(repoPath) + (hash ? '#' + hash : '');
    });
  };
}

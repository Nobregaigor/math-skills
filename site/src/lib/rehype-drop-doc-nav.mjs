import { visit, SKIP } from 'unist-util-visit';

// The Lean chapters open with "Previous · Next · Guide index" link lines written for GitHub.
// The site already gives every page a sidebar and a pager, so those lines are dropped when rendering.
// Only a paragraph made entirely of such links is removed; the markdown itself is untouched.
const NAV = /^(previous|next|guide index)\b/i;
const text = (n) => (n.type === 'text' ? n.value : (n.children ?? []).map(text).join(''));

export default function rehypeDropDocNav() {
  return (tree) => {
    visit(tree, 'element', (node, index, parent) => {
      if (node.tagName !== 'p' || !parent || index == null) return;
      const links = node.children.filter((c) => c.type === 'element' && c.tagName === 'a');
      const rest = node.children.filter((c) => !(c.type === 'element' && c.tagName === 'a'));
      if (!links.length || !links.every((a) => NAV.test(text(a).trim()))) return;
      if (rest.some((c) => text(c).replace(/[·\s]/g, '') !== '')) return;
      parent.children.splice(index, 1);
      return [SKIP, index];
    });
  };
}

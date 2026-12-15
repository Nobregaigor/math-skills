import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';
import { fileURLToPath } from 'node:url';
import remarkMath from 'remark-math';
import rehypeKatex from 'rehype-katex';
import rehypeRepoLinks from './src/lib/rehype-repo-links.mjs';
import rehypeDropDocNav from './src/lib/rehype-drop-doc-nav.mjs';

const repoRoot = fileURLToPath(new URL('..', import.meta.url)).replace(/\/$/, '');

// Code theme built from the site's own tokens (DESIGN.md): night violet panel, pink keywords, sky types, mint strings.
const certificateNight = {
  name: 'certificate-night',
  type: 'dark',
  colors: { 'editor.background': '#22105e', 'editor.foreground': '#efeaff' },
  tokenColors: [
    { scope: ['comment', 'punctuation.definition.comment'], settings: { foreground: '#a597dd', fontStyle: 'italic' } },
    { scope: ['keyword', 'storage', 'keyword.control', 'keyword.other'], settings: { foreground: '#ff8fc8' } },
    { scope: ['entity.name.type', 'support.type', 'entity.name.class', 'storage.type'], settings: { foreground: '#8fd3ff' } },
    { scope: ['entity.name.function', 'support.function', 'entity.name.theorem'], settings: { foreground: '#ffc93c' } },
    { scope: ['string', 'constant.character'], settings: { foreground: '#28c4a0' } },
    { scope: ['constant.numeric', 'constant.language'], settings: { foreground: '#ffb199' } },
    { scope: ['variable', 'variable.parameter'], settings: { foreground: '#efeaff' } },
  ],
};

// ponytail: GitHub Pages project URL; set `site` to the custom domain and drop `base` if one is bought.
export default defineConfig({
  site: 'https://nobregaigor.github.io',
  base: '/math-skills',
  trailingSlash: 'always', // one URL per page, matching the canonical
  integrations: [sitemap()],
  markdown: {
    remarkPlugins: [remarkMath],
    rehypePlugins: [rehypeKatex, rehypeDropDocNav, [rehypeRepoLinks, { repoRoot }]],
    shikiConfig: { theme: certificateNight, wrap: false },
  },
});

import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';

// ponytail: GitHub Pages project URL; set `site` to the custom domain and drop `base` if one is bought.
export default defineConfig({
  site: 'https://nobregaigor.github.io',
  base: '/math-skills',
  trailingSlash: 'always', // one URL per page, matching the canonical
  integrations: [sitemap()],
});

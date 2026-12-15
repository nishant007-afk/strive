import { defineConfig } from 'astro/config';

// GitHub Pages project site: served from https://nishant007-afk.github.io/strive/
export default defineConfig({
  site: 'https://nishant007-afk.github.io',
  base: '/strive',
  output: 'static',
});

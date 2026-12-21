import { defineConfig } from 'astro/config';
import glsl from 'vite-plugin-glsl';

export default defineConfig({
  site: 'https://bruce121.github.io',
  output: 'static',
  vite: {
    plugins: [glsl()],
  },
});

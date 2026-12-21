# bruce121.github.io

Full-viewport **Gargantua** black hole homepage for [https://bruce121.github.io/](https://bruce121.github.io/), rendered in real time with RK2 Schwarzschild null-geodesic raymarching, Doppler beaming, photon ring, and gravitational lensing over Three.js r150 (with native WebGL fallback).

## Live Deployment

GitHub Pages serves the static root of the `blog` branch directly (`.nojekyll` + `index.html` + `favicon.svg`).

## Astro 5 Source Mirror (`astro-src/`)

A modular Astro 5 + Three.js + `vite-plugin-glsl` source mirror is included under `astro-src/` for future multi-page or GitHub Actions migration:

```bash
cd astro-src
npm install
npm run dev     # local dev server
npm run build   # static output in astro-src/dist/
```

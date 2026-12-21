# bruce121.github.io

Full-viewport **Gargantua** black hole homepage for [https://bruce121.github.io/](https://bruce121.github.io/), rendered in real time with RK2 Schwarzschild null-geodesic raymarching, Doppler beaming, photon ring, and gravitational lensing over Three.js r150 (with native WebGL fallback).

## Performance & Quality Modes

- **流畅 (Default)**: `0.65×` render scale, `1.0` DPR cap, `96` raymarch steps, `60 FPS` soft cap.
- **均衡**: `0.85×` render scale, `1.25` DPR cap, `124` raymarch steps, `60 FPS` soft cap.
- **高画质**: `1.00×` render scale, `1.75` DPR cap, `188` raymarch steps, uncapped FPS.
- Fine-tune resolution manually via the `Render Scale` slider inside `Params`; rendering pauses automatically when the tab is hidden (`visibilitychange`).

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

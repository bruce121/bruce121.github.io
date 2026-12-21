# bruce121.github.io

Full-viewport **Gargantua** black hole homepage for [https://bruce121.github.io/](https://bruce121.github.io/), rendered in real time with RK2 Schwarzschild null-geodesic raymarching, Doppler beaming, photon ring, gravitational lensing, and an interactive **SLINGSHOT · 穿越** mission over Three.js r150 (with native WebGL fallback).

## Interactive Features

- **Orbit & Camera Controls**: Drag to orbit, scroll or two-finger pinch to zoom, camera presets (`Hero`, `Edge-On`, `Polar`, `Dive`), and live shader parameters (`Disk Spin`, `Doppler Beaming`, `Exposure`, `Disk Tilt`, `CRT Scan`, `Cinema`).
- **SLINGSHOT · 穿越**: Choose payload jettison (`KEEP ALL`, `LANDER 1`, `TARS + LANDER`) and fire `DETACH & BURN` (`Space`) inside the golden Oberth periapsis window to receive a relativistic time-difference log — or miss/keep all mass to experience dual-perspective black hole infall (`INFALLING (τ)` blueshifted aberration & tidal stretch vs. `OBSERVER (t)` redshifted horizon freeze with timeline scrubbing).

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

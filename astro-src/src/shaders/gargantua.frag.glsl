precision highp float;

uniform vec2  uResolution;
uniform float uTime;
uniform vec3  uCamPos;
uniform vec3  uCamTarget;
uniform float uRoll;
uniform float uDoppler;
uniform float uExposure;
uniform float uSteps;
uniform float uStepMult;

const float RS = 1.0;
const float PI = 3.14159265359;
const float R_DISK_IN = 2.05;
const float R_DISK_OUT = 10.60;

float hash21(vec2 p) {
  p = fract(p * vec2(123.34, 456.21));
  p += dot(p, p + 45.32);
  return fract(p.x * p.y);
}

float hash31(vec3 p) {
  p = fract(p * vec3(443.8975, 397.2973, 491.1871));
  p += dot(p.zxy, p.yxz + 19.19);
  return fract(p.x * p.y * p.z);
}

float noise2(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);
  float a = hash21(i);
  float b = hash21(i + vec2(1.0, 0.0));
  float c = hash21(i + vec2(0.0, 1.0));
  float d = hash21(i + vec2(1.0, 1.0));
  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm2(vec2 p) {
  float v = 0.0;
  float amp = 0.5;
  mat2 m = mat2(0.80, -0.60, 0.60, 0.80);
  for (int i = 0; i < 4; i++) {
    v += amp * noise2(p);
    p = m * p * 2.04 + vec2(13.7, 7.3);
    amp *= 0.5;
  }
  return v;
}

float noise3(vec3 p) {
  vec3 i = floor(p);
  vec3 f = fract(p);
  vec3 u = f * f * (3.0 - 2.0 * f);
  float n000 = hash31(i + vec3(0.0, 0.0, 0.0));
  float n100 = hash31(i + vec3(1.0, 0.0, 0.0));
  float n010 = hash31(i + vec3(0.0, 1.0, 0.0));
  float n110 = hash31(i + vec3(1.0, 1.0, 0.0));
  float n001 = hash31(i + vec3(0.0, 0.0, 1.0));
  float n101 = hash31(i + vec3(1.0, 0.0, 1.0));
  float n011 = hash31(i + vec3(0.0, 1.0, 1.0));
  float n111 = hash31(i + vec3(1.0, 1.0, 1.0));
  float nx00 = mix(n000, n100, u.x);
  float nx10 = mix(n010, n110, u.x);
  float nx01 = mix(n001, n101, u.x);
  float nx11 = mix(n011, n111, u.x);
  return mix(mix(nx00, nx10, u.y), mix(nx01, nx11, u.y), u.z);
}

vec3 starLayer(vec3 dir, float scale, float density) {
  vec3 p = dir * scale;
  vec3 id = floor(p);
  vec3 f = fract(p) - 0.5;
  float rnd = hash31(id);
  if (rnd < density) return vec3(0.0);
  vec3 jitter = vec3(
    hash31(id + 1.13),
    hash31(id + 2.71),
    hash31(id + 5.39)
  ) - 0.5;
  float d = length(f - jitter * 0.62);
  float br = smoothstep(0.16, 0.0, d);
  float temp = hash31(id + 9.17);
  vec3 tint = mix(vec3(0.68, 0.82, 1.0), vec3(1.0, 0.86, 0.68), temp);
  float twinkle = 0.84 + 0.16 * sin(uTime * 1.4 + rnd * 90.0);
  float mag = pow(max((rnd - density) / max(1.0 - density, 0.001), 0.0001), 2.1);
  return tint * br * (0.55 + 2.8 * mag) * twinkle;
}

vec3 sampleSky(vec3 dir) {
  dir = normalize(dir);
  vec3 col = vec3(0.005, 0.007, 0.013);

  // Tilted faint galactic dust band
  vec3 gDir = normalize(vec3(
    dir.x * 0.92 + dir.y * 0.39,
    -dir.x * 0.39 + dir.y * 0.92,
    dir.z
  ));
  float band = exp(-abs(gDir.y) * 5.6);
  float neb1 = noise3(gDir * 3.8 + vec3(1.2, 0.0, -2.4));
  float neb2 = noise3(gDir * 7.6 - vec3(0.6, 2.1, 1.7));
  float dust = smoothstep(0.36, 0.86, neb1 * 0.68 + neb2 * 0.32);
  col += band * dust * vec3(0.032, 0.038, 0.062);
  col += band * pow(max(neb2, 0.0001), 3.0) * vec3(0.042, 0.026, 0.018);

  // Multi-scale stars (automatically lensed near Gargantua)
  col += starLayer(dir, 72.0, 0.962) * 1.05;
  col += starLayer(dir, 128.0, 0.968) * 0.65;
  col += starLayer(dir, 36.0, 0.984) * 1.45;
  return col;
}

// Seamless angular noise along orbiting polar disk coords
float diskTexture(float r, float angle, float t) {
  float omega = 1.65 / max(pow(max(r, 0.5), 1.35), 0.15);
  float twist = log(max(r, 0.1)) * 5.2;
  float a1 = angle - t * omega * 0.42 - twist;
  float a2 = angle - t * omega * 0.78 + twist * 0.55;

  vec2 u1 = vec2(cos(a1), sin(a1)) * (1.35 + r * 0.34);
  vec2 u2 = vec2(cos(a2), sin(a2)) * (2.6 + r * 0.62);

  float n1 = fbm2(u1 + vec2(r * 1.55, -r * 0.9));
  float n2 = fbm2(u2 + vec2(n1 * 1.2, r * 2.1));

  // Fine concentric fiery streaks characteristic of Gargantua
  float rings = 0.52 + 0.48 * sin(r * 11.5 - t * 0.85 + n1 * 4.4);
  float fineRings = 0.58 + 0.42 * sin(r * 26.0 + n2 * 5.2 - a1 * 2.0);
  float filaments = mix(n1, n2, 0.50) * (0.52 + 0.48 * rings) * (0.62 + 0.38 * fineRings);
  return clamp(pow(max(filaments, 0.0001), 1.32) * 1.28, 0.0, 1.0);
}

vec3 blackbodyPalette(float temp) {
  float t = clamp(temp, 0.0, 1.6);
  vec3 c0 = vec3(0.03, 0.004, 0.001);
  vec3 c1 = vec3(0.46, 0.085, 0.012);
  vec3 c2 = vec3(0.95, 0.36, 0.055);
  vec3 c3 = vec3(1.00, 0.72, 0.28);
  vec3 c4 = vec3(1.00, 0.96, 0.86);
  vec3 col = mix(c0, c1, smoothstep(0.0, 0.28, t));
  col = mix(col, c2, smoothstep(0.24, 0.68, t));
  col = mix(col, c3, smoothstep(0.60, 1.08, t));
  col = mix(col, c4, smoothstep(1.02, 1.54, t));
  return col;
}

vec4 evaluateDisk(vec3 hitPos, vec3 rayDir, float t) {
  float r = length(hitPos.xz);
  if (r < R_DISK_IN || r > R_DISK_OUT) return vec4(0.0);

  float radialNorm = (r - R_DISK_IN) / (R_DISK_OUT - R_DISK_IN);
  float innerFade = smoothstep(R_DISK_IN, R_DISK_IN + 0.72, r);
  float outerFade = pow(max(1.0 - smoothstep(R_DISK_OUT * 0.36, R_DISK_OUT, r), 0.0001), 2.15);
  float env = innerFade * outerFade;
  if (env <= 0.001) return vec4(0.0);

  float angle = atan(hitPos.z, hitPos.x);
  float tex = diskTexture(r, angle, t);

  // Temperature drops outward from inner superheated ring
  float heat = pow(max(1.0 - radialNorm, 0.0001), 2.05);
  float innerBoost = exp(-max(r - R_DISK_IN - 0.18, 0.0) * 1.65);
  float temp = (0.20 + 1.02 * heat) * (0.34 + 1.06 * tex) + innerBoost * 0.48;

  // Relativistic Doppler beaming (left approaching side hotter & brighter)
  vec3 tang = normalize(vec3(hitPos.z, 0.0, -hitPos.x));
  float toward = dot(tang, -normalize(rayDir));
  float beta = clamp(0.46 / sqrt(max(r, 1.0)), 0.05, 0.42);
  float dop = pow(max(1.0 + toward * beta * 1.50 * uDoppler * 1.45, 0.28), 2.15);
  float gravRed = sqrt(clamp(1.0 - RS / max(r, RS + 0.05), 0.22, 1.0));

  vec3 col = blackbodyPalette(temp * (0.76 + 0.30 * dop) * (0.78 + 0.22 * gravRed));
  float blueShift = smoothstep(0.28, 0.95, toward) * uDoppler * innerBoost * 0.28;
  col = mix(col, col * vec3(0.90, 0.96, 1.15), blueShift);

  float alpha = clamp(env * (0.10 + 0.88 * tex) * (0.42 + 0.58 * heat), 0.0, 0.88);
  float intensity = (0.28 + 2.15 * heat + innerBoost * 1.20) * (0.36 + 0.94 * tex) * dop;
  return vec4(col * intensity, alpha);
}

vec3 acesFilm(vec3 x) {
  float a = 2.51;
  float b = 0.03;
  float c = 2.43;
  float d = 0.59;
  float e = 0.14;
  return clamp((x * (a * x + b)) / (x * (c * x + d) + e), 0.0, 1.0);
}

void main() {
  vec2 uv = (gl_FragCoord.xy - 0.5 * uResolution.xy) / max(uResolution.y, 1.0);

  // Camera basis with cinematic Interstellar roll
  vec3 forward = normalize(uCamTarget - uCamPos);
  vec3 worldUp = vec3(0.0, 1.0, 0.0);
  vec3 right0 = normalize(cross(forward, worldUp));
  vec3 up0 = cross(right0, forward);
  float cr = cos(uRoll);
  float sr = sin(uRoll);
  vec3 right = right0 * cr + up0 * sr;
  vec3 up = -right0 * sr + up0 * cr;

  float fov = 1.52;
  vec3 dir = normalize(forward * fov + right * uv.x + up * uv.y);
  vec3 pos = uCamPos;

  vec3 accumCol = vec3(0.0);
  float transmittance = 1.0;
  bool hitHorizon = false;
  float minR = length(pos);
  float prevY = pos.y;
  vec3 prevPos = pos;
  float maxDist = 42.0;

  int maxSteps = int(clamp(uSteps, 40.0, 200.0));
  for (int i = 0; i < 200; i++) {
    if (i >= maxSteps) break;

    float r2 = max(dot(pos, pos), 0.0001);
    float r = sqrt(r2);
    minR = min(minR, r);

    if (r < RS * 1.015 || (r < RS * 1.45 && dot(pos, dir) < 0.0)) {
      hitHorizon = true;
      break;
    }
    if (r > maxDist && dot(pos, dir) > 0.0) {
      break;
    }

    // Live angular momentum h = |p x dir| stays exact under unit-speed renormalization
    vec3 hVec = cross(pos, dir);
    float h2 = dot(hVec, hVec);

    // Adaptive affine step: keep RK2 tight near photon sphere, accelerate in flat far field
    float farBlend = smoothstep(3.4, 9.0, r);
    float stepScale = mix(min(uStepMult, 1.0), uStepMult, farBlend);
    float maxH = mix(0.42, 0.82, farBlend * clamp(uStepMult - 1.0, 0.0, 1.0));
    float hFactor = clamp(0.055 * (r - 0.50), 0.018, maxH);
    float planeFactor = mix(0.66, 1.0, smoothstep(0.0, 0.85, abs(pos.y)));
    float dt = min(hFactor * planeFactor * stepScale, 1.05);

    // RK2 midpoint integration for exact Schwarzschild null geodesic
    vec3 acc1 = -1.5 * RS * h2 * pos / max(r2 * r2 * r, 0.0001);
    vec3 midPos = pos + dir * (0.5 * dt);
    vec3 midDir = normalize(dir + acc1 * (0.5 * dt));
    float mr2 = max(dot(midPos, midPos), 0.0001);
    float mr = sqrt(mr2);
    vec3 mhVec = cross(midPos, midDir);
    float mh2 = dot(mhVec, mhVec);
    vec3 acc2 = -1.5 * RS * mh2 * midPos / max(mr2 * mr2 * mr, 0.0001);

    prevPos = pos;
    prevY = pos.y;
    pos += midDir * dt;
    dir = normalize(dir + acc2 * dt);

    // Exact plane-crossing interpolation removes stepping bands
    if (prevY * pos.y <= 0.0) {
      float denom = prevY - pos.y;
      float frac = abs(denom) > 0.00001 ? clamp(prevY / denom, 0.0, 1.0) : 0.5;
      vec3 hitPos = mix(prevPos, pos, frac);
      vec4 dSample = evaluateDisk(hitPos, dir, uTime);
      accumCol += transmittance * dSample.rgb * 0.96;
      transmittance *= (1.0 - dSample.a * 0.82);
      if (transmittance < 0.015) break;
    }

    // Very subtle volumetric glow around equatorial disk plane
    float pr = length(pos.xz);
    float thickness = 0.055 + 0.065 * smoothstep(R_DISK_IN, R_DISK_OUT, pr);
    if (abs(pos.y) < thickness * 2.2 && pr > R_DISK_IN * 0.96 && pr < R_DISK_OUT) {
      float slab = exp(-(pos.y * pos.y) / max(thickness * thickness, 0.0004));
      float env = smoothstep(R_DISK_IN * 0.96, R_DISK_IN + 0.7, pr)
                * pow(max(1.0 - smoothstep(R_DISK_OUT * 0.45, R_DISK_OUT, pr), 0.0001), 1.6);
      float vHeat = pow(max(1.0 - (pr - R_DISK_IN) / (R_DISK_OUT - R_DISK_IN), 0.0001), 1.85);
      float vGlow = slab * env * dt * (0.14 + 0.48 * vHeat);
      vec3 vCol = blackbodyPalette(0.42 + 0.88 * vHeat);
      accumCol += transmittance * vCol * vGlow * 0.52;
      transmittance *= exp(-vGlow * 0.08);
    }
  }

  // Razor-sharp critical photon ring (only on escaping grazing rays near r = 1.5 * rs)
  float ringDist = abs(minR - RS * 1.50);
  float photonRing = hitHorizon ? 0.0 : exp(-ringDist * 18.0) * 1.15;
  float softHalo = hitHorizon ? 0.0 : exp(-max(minR - RS * 1.52, 0.0) * 1.9) * 0.22;
  accumCol += transmittance * vec3(1.0, 0.82, 0.54) * photonRing;
  accumCol += transmittance * vec3(0.95, 0.52, 0.22) * softHalo;

  vec3 bg = hitHorizon ? vec3(0.0) : sampleSky(dir);
  vec3 color = accumCol + transmittance * bg;

  // Exposure + ACES filmic tone map + subtle warm bloom compression
  color *= uExposure;
  color = acesFilm(color);
  color = pow(max(color, 0.0001), vec3(1.0 / 2.2));

  // Subtle film grain to prevent banding on dark gradients
  float g = (hash21(gl_FragCoord.xy + fract(uTime) * 137.0) - 0.5) * 0.012;
  color = clamp(color + g, 0.0, 1.0);

  gl_FragColor = vec4(color, 1.0);
}

/// <reference types="astro/client" />

declare module '*.glsl' {
  const shader: string;
  export default shader;
}

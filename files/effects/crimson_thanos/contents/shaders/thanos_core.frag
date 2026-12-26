#version 140
uniform sampler2D sampler;
uniform float progress;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
in vec2 texcoord0;
out vec4 fragColor;
void main() {
  vec2 uv = texcoord0;
  vec2 grain = floor(uv * 220.0);
  float start = uv.x * 0.55 + noise(uv * 9.0) * 0.25;
  float t = clamp((progress * 1.25 - start) / 0.3, 0.0, 1.0);
  vec2 drift = vec2(-0.12 - 0.18 * hash(grain), (hash(grain + 7.0) - 0.3) * 0.25) * t * t;
  vec2 p = uv + drift;
  float keep = step(t, hash(grain + 3.0) * 0.9 + 0.1) * (1.0 - smoothstep(0.7, 1.0, t));
  vec4 c = texture(sampler, clamp(p, 0.0, 1.0)) * keep;
  c.rgb = mix(c.rgb, vec3(0.45, 0.04, 0.1) * c.a, t * 0.6);
  fragColor = c;
}

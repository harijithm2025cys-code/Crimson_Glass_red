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
  float d = distance(uv, vec2(0.5)) * 1.3 + (noise(uv * 7.0) - 0.5) * 0.45 + (noise(uv * 23.0) - 0.5) * 0.15;
  float r = mix(1.35, -0.35, progress);
  float inside = 1.0 - smoothstep(r - 0.02, r + 0.02, d);
  float edge = smoothstep(r - 0.18, r, d) * inside * smoothstep(0.0, 0.1, progress);
  vec4 c = texture(sampler, uv);
  c.rgb = mix(c.rgb, vec3(0.12, 0.0, 0.03) * c.a, edge);
  c *= inside;
  fragColor = c;
}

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
  float gap = 1.0 - progress;
  vec4 c = vec4(0.0);
  vec2 n = vec2(7.0, 5.0);
  for (int y = -2; y <= 2; y++) for (int x = -2; x <= 2; x++) {
    vec2 cell = floor(uv * n) + vec2(x, y);
    if (cell.x < 0.0 || cell.y < 0.0 || cell.x >= n.x || cell.y >= n.y) continue;
    vec2 off = (vec2(hash(cell), hash(cell + 9.0)) - 0.5) * 0.5 * gap * gap;
    vec2 p = uv - off;
    if (floor(p * n) == cell) c = texture(sampler, p);
  }
  c *= smoothstep(0.0, 0.35, progress);
  fragColor = c;
}

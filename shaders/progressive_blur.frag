#include <flutter/runtime_effect.glsl>

// تغبيش متدرّج: قوته بتقل بنعومة من فوق لتحت، من غير طبقات ولا خطوط.
uniform vec2 uSize;
uniform float uHeight;
uniform float uRadius;
uniform vec2 uDirection;
uniform sampler2D uTexture;

out vec4 fragColor;

void main() {
  vec2 pos = FlutterFragCoord().xy;
  vec2 uv = pos / uSize;
  vec2 texel = uDirection / uSize;
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
  texel.y = -texel.y;
#endif
  float radius = uRadius * (1.0 - smoothstep(0.35, 1.0, pos.y / uHeight));
  if (radius < 0.5) {
    fragColor = texture(uTexture, uv);
    return;
  }
  float stepSize = radius / 16.0;
  vec4 sum = vec4(0.0);
  float total = 0.0;
  for (int i = -16; i <= 16; i++) {
    float x = float(i) / 7.0;
    float weight = exp(-0.5 * x * x);
    sum += texture(uTexture, uv + texel * (float(i) * stepSize)) * weight;
    total += weight;
  }
  fragColor = sum / total;
}

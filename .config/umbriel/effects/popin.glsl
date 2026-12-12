// Umbriel's native popin clamps progress to 0..1, so the overshoot uses
// umbriel_progress. Only the content scales; the border stays put.
const float START = 0.92;   // content scale at the start
const float EXTRA = 0.15;   // amplify the spring overshoot

vec4 animation(vec2 uv) {
  float p = umbriel_clamped_progress;
  float e = umbriel_progress;

  float s = mix(START, 1.0, e) + EXTRA * max(e - 1.0, 0.0);
  vec2 src = (uv - 0.5) / s + 0.5;

  if (src.x < 0.0 || src.x > 1.0 || src.y < 0.0 || src.y > 1.0) return vec4(0.0);

  return umbriel_sample(src) * p;
}

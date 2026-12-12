// Slide in from the right, out to the right.
const float DISTANCE = 0.6;   // travel distance, fraction of window width
const float SOFT     = 0.15;  // edge softness
const float STRETCH  = 3.0;   // how far overshoot widens the window

vec4 animation(vec2 uv) {
  float p    = umbriel_clamped_progress;
  float over = max(umbriel_progress - 1.0, 0.0);  // > 0 only while overshooting

  float v = umbriel_direction > 0.0 ? p : 1.0 - p;

  // Positive offset means the window sits right of its target position.
  float offset = (1.0 - v) * DISTANCE;
  vec2 src = vec2(uv.x - offset, uv.y);

  // Overshoot widens the window instead of moving it: a position past the
  // target would leave a gap at the trailing edge.
  src.x = (src.x - 0.5) / (1.0 + STRETCH * over) + 0.5;

  if (src.x < 0.0 || src.x > 1.0) return vec4(0.0);

  float mask = smoothstep(0.0, SOFT, src.x + v * SOFT);

  return umbriel_sample(src) * (v * mask);
}

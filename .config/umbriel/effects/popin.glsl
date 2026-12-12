// Popin + Fade mit Überschwingen. Umbriels natives Popin kappt den Fortschritt
// auf 0..1, deshalb läuft der Bounce hier über umbriel_progress.
// Der Rahmen bleibt stehen, nur der Inhalt skaliert.
const float START = 0.92;   // Startskalierung des Inhalts
const float EXTRA = 0.15;   // verstärkt den Überschwinger über den Feder-Ausschlag

vec4 animation(vec2 uv) {
  float p = umbriel_clamped_progress;
  float e = umbriel_progress;                     // kann überschwingen

  float s = mix(START, 1.0, e) + EXTRA * max(e - 1.0, 0.0);
  vec2 src = (uv - 0.5) / s + 0.5;

  if (src.x < 0.0 || src.x > 1.0 || src.y < 0.0 || src.y > 1.0) return vec4(0.0);

  return umbriel_sample(src) * p;                 // premultiplied
}

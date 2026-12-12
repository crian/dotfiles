// Slide + Fade: von rechts herein, nach rechts hinaus
const float DISTANCE = 0.6;   // Strecke, Anteil der Fensterbreite
const float SOFT     = 0.15;  // Weichheit der Kante
const float STRETCH  = 3.0;   // Wie stark das Überschwingen die Breite aufzieht

vec4 animation(vec2 uv) {
  float p    = umbriel_clamped_progress;
  float over = max(umbriel_progress - 1.0, 0.0);  // > 0 nur beim Überschwingen

  // Sichtbarkeit: 0 = weg, 1 = voll da
  float v = umbriel_direction > 0.0 ? p : 1.0 - p;

  // Positiver Offset = Fenster sitzt rechts seiner Zielposition.
  float offset = (1.0 - v) * DISTANCE;
  vec2 src = vec2(uv.x - offset, uv.y);

  // Überschwingen als elastische Breite statt als Position: eine Position
  // jenseits des Ziels würde an der nachlaufenden Kante eine Lücke ins
  // Bild reißen.
  src.x = (src.x - 0.5) / (1.0 + STRETCH * over) + 0.5;

  if (src.x < 0.0 || src.x > 1.0) return vec4(0.0);

  // Weiche Kante an der nachlaufenden Seite (links), die im Bild bleibt
  float mask = smoothstep(0.0, SOFT, src.x + v * SOFT);

  return umbriel_sample(src) * (v * mask); // premultiplied
}

// Le "masque" de la salle : du noir tout autour, avec un trou ovale au milieu.
// Plus "rayon" est petit, plus la salle semble étroite (on rentre dans le corps).
// Le bord ondule doucement, comme une paroi d'organe qui respire.
shader_type canvas_item;

uniform float rayon = 1.6;
uniform float douceur = 0.25;
uniform float respiration = 0.025;
uniform vec4 couleur : source_color = vec4(0.03, 0.0, 0.01, 1.0);

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	float angle = atan(p.y, p.x);
	float bord = rayon
		+ sin(angle * 5.0 + TIME * 0.8) * respiration
		+ sin(angle * 3.0 - TIME * 1.3) * respiration;
	float alpha = smoothstep(bord - douceur, bord, length(p));
	COLOR = vec4(couleur.rgb, alpha * couleur.a);
}

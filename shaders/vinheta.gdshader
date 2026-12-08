shader_type canvas_item;
// Vinheta pulsante: escurece as bordas da tela e "respira" devagar.
// Use em um ColorRect que cubra a tela inteira (Mouse > Filter = Ignore).

// Cor da vinheta. O alfa da cor multiplica a intensidade.
uniform vec4 cor : source_color = vec4(0.06, 0.0, 0.02, 1.0);
// Opacidade máxima nas bordas (0 = invisível, 1 = totalmente escuro).
uniform float intensidade : hint_range(0.0, 1.0) = 0.8;
// Distância do centro onde a vinheta começa (0 = centro, 1 = meio da borda).
uniform float raio : hint_range(0.0, 1.5) = 0.5;
// Largura da transição entre claro e escuro (maior = mais suave).
uniform float suavidade : hint_range(0.01, 1.0) = 0.6;
// Pulsos por segundo.
uniform float velocidade : hint_range(0.0, 3.0) = 0.35;
// Quanto o raio varia a cada pulso (0 = vinheta parada).
uniform float pulso : hint_range(0.0, 0.5) = 0.12;

void fragment() {
	// Distância do centro: 0 no meio, 1 no meio de cada borda, ~1.41 nos cantos
	float d = length((UV - vec2(0.5)) * 2.0);
	// Onda suave entre 0 e 1
	float onda = sin(TIME * velocidade * TAU) * 0.5 + 0.5;
	// No pulso a vinheta fecha um pouco (raio menor)
	float r = raio - pulso * onda;
	float v = smoothstep(r, r + suavidade, d);
	COLOR = vec4(cor.rgb, cor.a * intensidade * v);
}

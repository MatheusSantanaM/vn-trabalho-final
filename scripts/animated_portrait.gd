@tool
extends DialogicPortrait
## Portrait animado para o Dialogic usando AnimatedSprite2D.
## Cada personagem aponta (no .dch) para um SpriteFrames diferente.

@export_group("Main")
## Caminho do recurso SpriteFrames (.tres) com os frames do personagem.
@export_file("*.tres") var sprite_frames_path := ""
## Nome da animação dentro do SpriteFrames que será tocada em loop.
@export var animation_name := &"idle"
## Velocidade da animação em frames por segundo (2.0 = troca de frame a cada 0.5s).
@export_range(0.1, 30.0, 0.1) var fps := 2.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _update_portrait(passed_character: DialogicCharacter, passed_portrait: String) -> void:
	apply_character_and_portrait(passed_character, passed_portrait)

	if sprite == null:
		sprite = $AnimatedSprite2D

	if not ResourceLoader.exists(sprite_frames_path):
		push_warning("[AnimatedPortrait] SpriteFrames não encontrado: '%s'" % sprite_frames_path)
		return

	var frames: SpriteFrames = load(sprite_frames_path)
	sprite.sprite_frames = frames

	var anim := animation_name
	if not frames.has_animation(anim):
		anim = frames.get_animation_names()[0]

	frames.set_animation_speed(anim, fps)
	frames.set_animation_loop(anim, true)
	sprite.animation = anim

	# Garante que o pivô fique no centro-inferior, como o Dialogic espera.
	sprite.centered = false
	sprite.position = _frame_size() * Vector2(-0.5, -1)

	sprite.play(anim)


func _frame_size() -> Vector2:
	if sprite == null or sprite.sprite_frames == null:
		return Vector2.ZERO
	var tex := sprite.sprite_frames.get_frame_texture(sprite.animation, 0)
	return tex.get_size() if tex else Vector2.ZERO


func _get_covered_rect() -> Rect2:
	if sprite == null:
		return Rect2()
	return Rect2(sprite.position, _frame_size())


func _set_mirror(mirror: bool) -> void:
	if sprite:
		sprite.flip_h = mirror

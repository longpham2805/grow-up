extends Resource
class_name FishDesign

@export var id: String = "fish"
@export var display_name: String = "Fish"
@export_multiline var role: String = "Generic fish."
@export_multiline var personality: String = "Neutral."
@export var silhouette: String = "Balanced oval body, medium tail."
@export_multiline var animation_notes: String = "Head stays calm, tail carries most of the swim wave."

@export_group("Visual")
@export var body_texture: Texture2D
@export var body_scale: Vector2 = Vector2.ONE
@export var body_offset: Vector2 = Vector2.ZERO
@export var primary_color: Color = Color(1.0, 1.0, 1.0, 1.0)
@export var accent_color: Color = Color(0.70, 0.90, 1.0, 1.0)
@export var fin_color: Color = Color(0.80, 0.92, 1.0, 0.82)
@export var pattern_color: Color = Color(1.0, 1.0, 1.0, 0.65)
@export_enum("none", "stripes", "bars", "spots", "glow", "countershade") var pattern: String = "none"
@export_range(0, 5, 1) var pattern_count: int = 2
@export var tail_position: Vector2 = Vector2(-54.0, 0.0)
@export var tail_scale: Vector2 = Vector2.ONE
@export var top_fin_position: Vector2 = Vector2(-4.0, -25.0)
@export var top_fin_scale: Vector2 = Vector2.ONE
@export var bottom_fin_position: Vector2 = Vector2(8.0, 24.0)
@export var bottom_fin_scale: Vector2 = Vector2.ONE

@export_group("Animated Sprite")
@export var sprite_frames: SpriteFrames
@export var sprite_animation: String = "swim"
@export var sprite_scale: Vector2 = Vector2.ONE
@export var sprite_offset: Vector2 = Vector2.ZERO
@export_range(0.1, 3.0, 0.05) var sprite_speed_scale: float = 1.0

@export_group("Animation")
@export_enum("steady", "dart", "zigzag", "glide", "hover", "slither", "burst", "stalk") var swim_style: String = "steady"
@export_range(0.5, 14.0, 0.1) var swim_frequency: float = 6.0
@export_range(0.0, 0.45, 0.01) var tail_amplitude: float = 0.16
@export_range(0.0, 0.18, 0.005) var body_amplitude: float = 0.035
@export_range(0.0, 0.22, 0.005) var fin_amplitude: float = 0.07
@export_range(0.0, 3.0, 0.05) var fin_lag: float = 0.65
@export_range(0.0, 12.0, 0.1) var bob_amplitude: float = 4.0
@export_range(0.5, 14.0, 0.1) var bob_frequency: float = 6.0
@export_range(0.0, 0.18, 0.005) var pulse_amplitude: float = 0.0
@export_range(0.5, 12.0, 0.1) var pulse_frequency: float = 4.0

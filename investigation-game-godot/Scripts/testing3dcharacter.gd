extends CharacterBody3D

var speed
const WALK_SPEED = 5.0
const SPRINT_SPEED = 10.0
const JUMP_VELOCITY = 4.5
#Define a constante de sensibilidade do mouse, deixei assim pq é mais confortavel para mim
const SENSITIVITY = 0.005

#atribui a cabeça e camera, eu nomeei a cena de pov pq no fim do dia é oq ela é, se quiser renomear a vontade
@onready var head = $pov
@onready var camera = $pov/povcamera
@onready var shapecast = $pov/povcamera/ShapeCast3D
@onready var text = $"../Label3D"
@onready var interactable = $"../box"

#faz com que o mouse não seja um cursor e seja capturado pelo jogo
func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
#lida com input do mouse
func _unhandled_input(event):
	if event is InputEventMouseMotion:
		head.rotate_y(-event.relative.x * SENSITIVITY)
		camera.rotate_x(-event.relative.y * SENSITIVITY)
		#faz com que a camera seja limitada para baixo (-40 graus) e para cima (60 graus) para que n possa dar backflips
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-40), deg_to_rad(60))

var is_looking_at_interactable := false

func is_shapecast_colliding():
	is_looking_at_interactable = false
	for i in shapecast.get_collision_count():
		if shapecast.get_collider(i) == interactable:
			is_looking_at_interactable = true
			break
	text.visible = is_looking_at_interactable

func interact():
	if is_looking_at_interactable and Input.is_action_just_pressed("activate"):
		interactable.interact()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump. Removi pois não achei necessário
#	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
#		velocity.y = JUMP_VELOCITY
		
#Definindo a variavel de velocidade para ou velocidade normal de andar ou velocidade de correr
	if Input.is_action_pressed("sprint"):
		speed = SPRINT_SPEED
	else:
		speed = WALK_SPEED

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	#Leftward, rightward, etc... estão definidas em projeto > configurações do projeto > Input map
	var input_dir := Input.get_vector("leftward", "rightward", "forward", "backward")
	#adicionado para direção ser para onde o mouse esta olhando (removendo : antes do = e adicionando head antes do transform
	var direction = (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()
	is_shapecast_colliding()
	interact()

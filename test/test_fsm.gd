extends GutTest

var p
var sm

func before_each():
	p = add_child_autofree(load("res://player/Player.tscn").instantiate())
	sm = p.get_node("StateMachine")
	sm.set_physics_process(false)

func press(action):
	var e = InputEventAction.new()
	e.action = action
	e.pressed = true
	sm._unhandled_input(e)

func name_now():
	return String(sm.current_state.name)

func test_01_pocetno_stanje_idle():
	assert_eq(name_now(), "Idle")

func test_02_idle_u_move():
	sm._change_state("move")
	assert_eq(name_now(), "Move")

func test_03_skok_iz_idle():
	press("jump")
	assert_eq(name_now(), "Jump")

func test_04_nema_duplog_skoka():
	press("jump")
	var size = sm.states_stack.size()
	press("jump")
	assert_eq(sm.states_stack.size(), size)

func test_05_visina_nikad_negativna_i_slijetanje():
	press("jump")
	var j = sm.current_state
	for i in 120:
		if sm.current_state != j:
			break
		sm._physics_process(1.0 / 60)
		assert_true(j.height >= 0.0)
	assert_eq(name_now(), "Idle")

func test_06_brzina_u_granicama():
	press("jump")
	var j = sm.current_state
	for i in 30:
		j.move_horizontally(1.0 / 60, Vector2.RIGHT)
		assert_between(j.horizontal_speed, 0.0, j.max_horizontal_speed)

func test_07_napad_se_ne_ponavlja():
	press("attack")
	var size = sm.states_stack.size()
	press("attack")
	assert_eq(sm.states_stack.size(), size)

func test_08_nema_skoka_dok_traje_stagger():
	press("simulate_damage")
	press("jump")
	assert_eq(name_now(), "Stagger")

func test_09_nema_napada_dok_traje_stagger():
	press("simulate_damage")
	press("attack")
	assert_eq(name_now(), "Stagger")

func test_10_skok_iz_idle_ima_kontrolu_u_zraku():
	press("jump")
	assert_gt(sm.current_state.max_horizontal_speed, 0.0)

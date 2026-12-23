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

func sword():
	return p.get_node("BodyPivot/WeaponPivot/Offset/Sword")

func wait(n):
	sm.set_physics_process(true)
	await wait_physics_frames(n)

func test_ai1_jump_i_smjer():
	Input.action_press("move_right")
	press("jump")
	Input.action_release("move_right")
	assert_eq(name_now(), "Jump")
	assert_eq(sm.states_stack.size(), 2)

func test_ai2_skok_na_zadnjem_frejmu():
	press("jump")
	var j = sm.current_state
	while j.height > 0.0 or j.vertical_speed > 0.0:
		if j.height + (j.vertical_speed - j.gravity / 60.0) / 60.0 <= 0.0:
			break
		sm._physics_process(1.0 / 60)
	press("jump")
	assert_eq(sm.states_stack.size(), 2)
	sm._physics_process(1.0 / 60)
	assert_eq(name_now(), "Idle")

func test_ai3_tri_skoka_u_zraku():
	press("jump")
	for i in 3:
		press("jump")
	assert_eq(sm.states_stack.size(), 2)

func test_ai4_napad_pred_kraj_staggera():
	sm._change_state("stagger")
	press("attack")
	assert_eq(name_now(), "Stagger")
	sm._on_animation_finished("stagger")
	assert_eq(name_now(), "Idle")

func test_ai5_napad_i_stagger_isti_frejm():
	press("attack")
	sm._change_state("stagger")
	assert_eq(name_now(), "Stagger")
	await wait(90)
	sm._on_animation_finished("stagger")
	await wait(120)
	assert_eq(name_now(), "Idle")

func test_ai6_spam_napada_daje_kombo():
	press("attack")
	await wait(2)
	sword().set_attack_input_listening()
	var ev = InputEventAction.new()
	ev.action = "attack"
	ev.pressed = true
	for i in 5:
		sword()._unhandled_input(ev)
	var najveci = 0
	for i in 180:
		await wait(1)
		najveci = max(najveci, sword().combo_count)
	gut.p("Najveci kombo: %d" % najveci)
	assert_between(najveci, 1, 3)
	assert_eq(name_now(), "Idle")

func test_ai7_skok_iz_napada():
	press("attack")
	press("jump")
	assert_eq(name_now(), "Attack")

func test_ai8_jump_pa_attack_isti_frejm():
	sm._change_state("move")
	press("jump")
	press("attack")
	assert_eq(name_now(), "Attack")
	assert_eq(sm.states_stack.size(), 3)

func test_dodatni_napad_u_skoku_vraca_u_skok():
	press("jump")
	press("attack")
	await wait(150)
	assert_eq(name_now(), "Idle")

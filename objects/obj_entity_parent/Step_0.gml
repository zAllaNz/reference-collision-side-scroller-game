// Input do teclado
var _right = input_check(InputAction.MOVE_RIGHT);
var _left = input_check(InputAction.MOVE_LEFT);
var _down = input_check(InputAction.MOVE_DOWN);
var _jump_pressed = input_check_pressed(InputAction.JUMP);
var _jump = input_check(InputAction.JUMP);

move_direction = get_move_direction(_right, _left);
current_move_speed = update_movement_speed();
x_speed = calculate_x_speed();
move_hspeed = calculate_subpixel_x();

apply_gravity();
drop_through_platform(_down, _jump);
handle_jump(_jump, _jump_pressed);
move_vspeed = calculate_subpixel_y();

handle_collisions();
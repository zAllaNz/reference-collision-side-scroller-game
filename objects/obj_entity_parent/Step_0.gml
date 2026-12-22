// Input do teclado
var right = input_check(InputAction.MOVE_RIGHT);
var left = input_check(InputAction.MOVE_LEFT);
var jump_pressed = input_check_pressed(InputAction.JUMP);

move_direction = get_move_direction(right, left);
x_speed = calculate_x_speed();
move_hspeed = calculate_subpixel_x();
move_vspeed = calculate_subpixel_y();

apply_gravity();
handle_collisions();
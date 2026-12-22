// Input do teclado
var right = keyboard_check(ord("D"));
var left = keyboard_check(ord("A"));
var jump_pressed = keyboard_check_pressed(vk_space);

move_direction = get_move_direction(right, left);
x_speed = calculate_x_speed();
move_hspeed = calculate_subpixel_x();
move_vspeed = calculate_subpixel_y();

apply_gravity();
handle_collisions();
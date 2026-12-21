// Input do teclado
var right = keyboard_check(ord("D"));
var left = keyboard_check(ord("A"));

move_direction = get_move_direction(right, left);
x_speed = calculate_x_speed();
move_hspeed = calculate_subpixel_x();

handle_collisions();
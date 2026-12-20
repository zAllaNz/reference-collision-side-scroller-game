// Input do teclado
var right = keyboard_check(ord("D"));
var left = keyboard_check(ord("A"));

move_direction = get_move_direction(right, left);
x_speed = calculate_x_speed();
show_debug_message(x_speed);


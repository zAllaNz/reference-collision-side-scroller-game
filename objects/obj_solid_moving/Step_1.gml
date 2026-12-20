var _yy = y - _y;
var _xx = x - _x;
var distance = point_distance(_x, _y, x, y);
var dir = point_direction(_x, _y, x, y);
dx = lengthdir_x(distance, dir);
dy = lengthdir_y(distance, dir);

//show_debug_message(string(_y) + " : " + string(_yy));
//show_debug_message(_yy);
//show_debug_message(dx);
//show_debug_message(dy);

_y = y;
_x = x;

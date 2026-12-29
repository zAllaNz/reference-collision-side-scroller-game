draw_set_font(fnt_arial_12);
draw_text(10,0,"x: " + string(x));
draw_text(10,15,"y: " + string(y));
draw_text(10,30,"hspeed: " + string(current_move_speed));
draw_text(10,45,"hspeed: " + string(move_hspeed));
draw_text(10,60,"vspeed: " + string(move_vspeed));
draw_text(10,75,"subpixel_y: " + string(subpixel_y));
draw_text(10,90,"floor_platform: " + string(floor_platform));
draw_set_color(c_white);
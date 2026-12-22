var _x = floor((window_get_width()  - cam_w * escala) / 2);
var _y = floor((window_get_height() - cam_h * escala) / 2);

draw_clear(c_black);
gpu_set_blendenable(false);
draw_surface_ext(application_surface, _x, _y, escala, escala, 0, c_white, 1);
gpu_set_blendenable(true);

display_set_gui_maximize(escala, escala, _x, _y);
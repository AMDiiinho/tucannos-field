var cam = view_camera[0];
camera_set_view_pos(cam, camera_get_view_x(cam) - shake_ox, camera_get_view_y(cam) - shake_oy);
shake_ox = 0;
shake_oy = 0;
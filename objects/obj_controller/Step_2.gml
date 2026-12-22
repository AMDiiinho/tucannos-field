// aplica a tremida deste frame
if (global.shake > 0) {
    global.shake--;
    var f = global.shake_forca;
    shake_ox = irandom_range(-f, f);
    shake_oy = irandom_range(-f, f);
    var cam = view_camera[0];
    camera_set_view_pos(cam, camera_get_view_x(cam) + shake_ox, camera_get_view_y(cam) + shake_oy);
}
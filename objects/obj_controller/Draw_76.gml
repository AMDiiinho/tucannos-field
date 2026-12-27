// Pre Draw: roda depois que todos os objetos já posicionaram a câmera, então ninguém apaga a tremida
if (global.shake > 0) {
    global.shake--;
    var _f = min(global.shake_forca, ceil(global.shake / 4));   // perde força no final
    shake_ox = irandom_range(-_f, _f);
    shake_oy = irandom_range(-_f, _f);
    var _cam = view_camera[0];
    base_x = camera_get_view_x(_cam);
    base_y = camera_get_view_y(_cam);
    camera_set_view_pos(_cam, base_x + shake_ox, base_y + shake_oy);
    tremeu = true;
}

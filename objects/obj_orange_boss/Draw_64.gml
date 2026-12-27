// barra de vida, embaixo no centro (provisória, desenhada por código)
if (!instance_exists(obj_display) || !instance_exists(obj_inventario)) exit;
var _w = 160, _h = 6;
var _x = (obj_display.cam_w - _w) div 2;
var _y = obj_display.cam_h - 16;
with (obj_inventario) {
    ret(_x - 1, _y - 1, _w + 2, _h + 2, c_black, 1);
    ret(_x, _y, ceil(_w * max(0, other.hp) / other.hp_max), _h, make_color_rgb(240, 130, 40), 1);
}

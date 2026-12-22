var _cam = view_camera[0];
var _w = camera_get_view_width(_cam);
var _h = camera_get_view_height(_cam);
var _m = 32; // quanto do lado de fora aparece em salas grandes

var _cx = (room_width  <= _w) ? (room_width  - _w) / 2 : clamp(x - _w / 2, -_m, room_width  - _w + _m);
var _cy = (room_height <= _h) ? (room_height - _h) / 2 : clamp(y - _h / 2, -_m, room_height - _h + _m);

camera_set_view_pos(_cam, round(_cx), round(_cy));
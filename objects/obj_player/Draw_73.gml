var _cam = view_camera[0];
var _w = camera_get_view_width(_cam);
var _h = camera_get_view_height(_cam);
var _m = 32; // quanto do lado de fora aparece em salas grandes

// parte do mesmo pixel em que o jogador é desenhado
var _px = floor(x);
var _py = floor(y);

var _cx = (room_width  <= _w) ? floor((room_width  - _w) / 2) : clamp(_px - (_w div 2), -_m, room_width  - _w + _m);
var _cy = (room_height <= _h) ? floor((room_height - _h) / 2) : clamp(_py - (_h div 2), -_m, room_height - _h + _m);

camera_set_view_pos(_cam, _cx, _cy);
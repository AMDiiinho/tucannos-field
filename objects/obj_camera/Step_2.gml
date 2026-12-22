if (!instance_exists(obj_player)) exit;

var _dt = min(delta_time / 1000000, 0.05);
var _w  = camera_get_view_width(cam);
var _h  = camera_get_view_height(cam);

// onde a câmera quer estar: player no centro da tela
var _alvo_x = obj_player.x - _w / 2;
var _alvo_y = obj_player.y + OFFSET_Y - _h / 2;

// vai chegando perto suavemente (igual em qualquer FPS)
var _k = 1 - exp(-SUAVE * _dt);
cx += (_alvo_x - cx) * _k;
cy += (_alvo_y - cy) * _k;

// não mostra nada fora da room
cx = clamp(cx, 0, max(0, room_width  - _w));
cy = clamp(cy, 0, max(0, room_height - _h));

// posição em pixel inteiro: a pixel art não treme
camera_set_view_pos(cam, round(cx), round(cy));
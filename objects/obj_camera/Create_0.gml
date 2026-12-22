SUAVE    = 8;   // quanto maior, mais grudada no player (1 = bem solta, 20 = quase fixa)
OFFSET_Y = -8;  // sobe o centro um pouco, pra mirar no corpo e não nos pés

cam = view_camera[0];

// começa já em cima do player, sem deslizar do canto da room
var _w = camera_get_view_width(cam), _h = camera_get_view_height(cam);
cx = 0;
cy = 0;
if (instance_exists(obj_player)) {
    cx = obj_player.x - _w / 2;
    cy = obj_player.y + OFFSET_Y - _h / 2;
}
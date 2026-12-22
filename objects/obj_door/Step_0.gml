if (global.trocando_sala) exit;

var _p = instance_find(obj_player, 0);
if (_p == noone) exit;

// troca só quando o centro do jogador passa para dentro da área da porta
if (point_in_rectangle(_p.x, _p.y, bbox_left, bbox_top, bbox_right, bbox_bottom)) {
    global.trocando_sala = true;
    global.spawn_x = spawn_x;
    global.spawn_y = spawn_y;
    room_goto(destino);
}
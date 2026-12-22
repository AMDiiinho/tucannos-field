perto = false;
if (instance_exists(obj_player)) {
    var p = obj_player;
    perto = abs(p.x - (x + centro_dx)) <= alcance_x && abs(p.y - (y + centro_dy)) <= alcance_y
         && !p.atacando && pode_interagir();
    if (perto && keyboard_check_pressed(ord("E"))) interagir();
}
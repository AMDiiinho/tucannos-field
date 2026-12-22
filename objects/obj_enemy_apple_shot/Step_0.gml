// rebatida: corrige levemente a rota em direção ao alvo (só se ele estiver mais ou menos na frente)
if (rebatido && instance_exists(alvo)) {
    var _dif = angle_difference(point_direction(x, y, alvo.x, alvo.y - 9), dir);
    if (abs(_dif) < 40) dir += clamp(_dif, -1.5, 1.5);
}

x += lengthdir_x(vel, dir);
y += lengthdir_y(vel, dir);

if (!rebatido) {
    // acertou o player
    var _p = instance_place(x, y, obj_player);
    if (_p != noone) {
        with (_p) tomar_dano(other.dano);
        instance_destroy();
        exit;
    }
}
else {
    // rebatida: acerta macieiras
    var _a = instance_place(x, y, obj_enemy_apple);
    if (_a != noone) {
        _a.levar_tiro(1);
        instance_destroy();
        exit;
    }
}

// passa por cima dos arbustos, mas quebra em qualquer outra parede
var _ws = ds_list_create();
var _nw = instance_place_list(x, y, obj_wall, _ws, false);
var _quebrou = false;
for (var i = 0; i < _nw; i++) {
    if (_ws[| i].object_index != obj_bush) { _quebrou = true; break; }
}
ds_list_destroy(_ws);
if (_quebrou) { instance_destroy(); exit; }
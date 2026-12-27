// espera junto com o player enquanto ele está congelado
if (obj_player.hitstop > 0) exit;

var lista = ds_list_create();
var n = instance_place_list(x, y, obj_enemy_orange, lista, false);

for (var i = 0; i < n; i++) {
    var e = lista[| i];
    if (ds_list_find_index(atingidos, e) == -1) {
        ds_list_add(atingidos, e);
        var dir = point_direction(obj_player.x, obj_player.y, e.x, e.y);
        with (e) tomar_hit(other.dano, dir, other.forte);

        // hitstop e tremida: golpe forte pesa mais que o fraco
        var _hs = forte ? 5 : 3;
        obj_player.hitstop = _hs;
        e.hitstop = _hs;
        global.shake = forte ? 4 : 2;
        global.shake_forca = 1;
    }
}
ds_list_destroy(lista);

// mini boss: acerta a caixa do corpo dele
var _eu = id;
with (obj_orange_boss) {
    if (ds_list_find_index(_eu.atingidos, id) == -1
        && rectangle_in_rectangle(_eu.bbox_left, _eu.bbox_top, _eu.bbox_right, _eu.bbox_bottom, x - 30, y - 56, x + 30, y) > 0
        && vulneravel(_eu.forte)) {
        ds_list_add(_eu.atingidos, id);
        var _rebate = (_eu.forte && estado == "rolar" && fase == 1);
        var _hs = _rebate ? 9 : (_eu.forte ? 6 : 3);   // rebater a bola pesa mais
        obj_player.hitstop = _hs;
        hitstop = _hs;
        global.shake = _eu.forte ? 6 : 2;
        global.shake_forca = _eu.forte ? 2 : 1;
        tomar_hit(_eu.forte, point_direction(obj_player.x, obj_player.y, x, y));
    }
}

// rebate maçãs atiradas
var _tiros = ds_list_create();
var _nt = instance_place_list(x, y, obj_enemy_apple_shot, _tiros, false);
for (var i = 0; i < _nt; i++) {
    var _t = _tiros[| i];
    if (!_t.rebatido) {
        _t.rebatido = true;
        _t.vel *= 1.6;   // volta mais rápida
        var _dir = point_direction(obj_player.x, obj_player.y - 12, _t.x, _t.y);

		// assistência de mira: procura a macieira mais alinhada com a direção do rebate
		var _melhor = noone;
		var _menor  = 45;   // cone em graus
		with (obj_enemy_apple) {
		    var _d = abs(angle_difference(point_direction(_t.x, _t.y, x, y - 9), _dir));
		    if (_d < _menor) { _menor = _d; _melhor = id; }
		}
		if (_melhor != noone) {
		    var _ang = point_direction(_t.x, _t.y, _melhor.x, _melhor.y - 9);
		    _dir += angle_difference(_ang, _dir) * 0.7;   // puxa 70% pra ela
		}

		_t.dir  = _dir;
		_t.alvo = _melhor;

        obj_player.hitstop = 4;
        global.shake = 3;
        global.shake_forca = 1;
    }
}
ds_list_destroy(_tiros);

duracao--;
if (duracao <= 0) instance_destroy();
if (global.grade_ia != -1) mp_grid_destroy(global.grade_ia);

var _c  = 4;
var _gw = ceil(room_width  / _c);
var _gh = ceil(room_height / _c);
global.grade_ia = mp_grid_create(0, 0, _gw, _gh, _c, _c);

// tamanho do corpo da laranja em volta da origem (pés)
var _m = spr_enemy_orange_idle;
var _l = sprite_get_xoffset(_m) - sprite_get_bbox_left(_m);
var _r = sprite_get_bbox_right(_m) - sprite_get_xoffset(_m);
var _t = sprite_get_yoffset(_m) - sprite_get_bbox_top(_m);
var _b = sprite_get_bbox_bottom(_m) - sprite_get_yoffset(_m);

// célula bloqueada = uma laranja parada no centro dela encostaria numa parede/arbusto
for (var _i = 0; _i < _gw; _i++) {
    for (var _j = 0; _j < _gh; _j++) {
        var _px = _i * _c + _c / 2;
        var _py = _j * _c + _c / 2;
        if (collision_rectangle(_px - _l, _py - _t, _px + _r, _py + _b, obj_wall, false, true) != noone) {
            mp_grid_add_cell(global.grade_ia, _i, _j);
        }
    }
}
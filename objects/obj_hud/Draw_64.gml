if (!instance_exists(obj_player)) exit;

var _x = hud_x, _y = hud_y + sprite_get_yoffset(spr_player_life_icon) * HUD_ESCALA;
if (tremer > 0) _x += irandom_range(-1, 1);

for (var _i = 0; _i < obj_player.hp_max / 2; _i++) {
    var _meios = clamp(obj_player.hp - _i * 2, 0, 2);    // quanto sobra neste coração: 2 cheio, 1 metade, 0 vazio
    var _pisca = (flash > 0 && _i == atingido);
    if (_pisca) gpu_set_fog(true, c_white, 0, 1);
    draw_sprite_ext(spr_player_life_icon, 2 - _meios, _x + _i * CORACAO_DIST * HUD_ESCALA, _y, HUD_ESCALA, HUD_ESCALA, 0, c_white, 1);
    if (_pisca) gpu_set_fog(false, c_white, 0, 0);
}

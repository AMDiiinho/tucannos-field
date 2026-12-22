if (!instance_exists(obj_player)) exit;

var _x = hud_x, _y = hud_y;
if (tremer > 0) {
    _x += irandom_range(-tremer_amp, tremer_amp);
    if (tremer_amp > 1) _y += irandom_range(-1, 1);
}

// ícones
draw_sprite(spr_player_life_icon,   0, _x + ICONE_VIDA_X, _y + ICONE_VIDA_Y);
draw_sprite(spr_player_energy_icon, 0, _x + ICONE_EN_X,   _y + ICONE_EN_Y);

// molduras com o fundo vazio
draw_sprite(spr_player_lifebar_frame,   0, _x + MOLDURA_VIDA_X, _y + MOLDURA_VIDA_Y);
draw_sprite(spr_player_energybar_frame, 0, _x + MOLDURA_EN_X,   _y + MOLDURA_EN_Y);

// vida: rastro laranja + barra vermelha
desenhar_barra(spr_player_lifebar_trail, spr_player_lifebar,
    vida_rastro, vida_mostrada, obj_player.hp_max,
    _x + MOLDURA_VIDA_X + DENTRO_X, _y + MOLDURA_VIDA_Y + DENTRO_Y, HP_W, flash > 0);

// energia: rastro verde escuro + barra verde
desenhar_barra(spr_player_energybar_trail, spr_player_energybar,
    en_rastro, obj_player.energia, obj_player.energia_max,
    _x + MOLDURA_EN_X + DENTRO_X, _y + MOLDURA_EN_Y + DENTRO_Y, EN_W, flash_e > 0);
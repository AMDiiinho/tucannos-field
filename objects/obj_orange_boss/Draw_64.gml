// barra de vida, embaixo no centro: miniatura dela + barra segmentada como uma régua
if (!instance_exists(obj_display)) exit;

var _sobrepoe = 3;   // px da ponta da barra que ficam atrás do ícone
var _icone_w = sprite_get_width(spr_orange_boss_icon) - _sobrepoe;
var _icone_h = sprite_get_height(spr_orange_boss_icon);
var _x = (obj_display.cam_w - _icone_w - sprite_get_width(spr_orange_boss_lifebar)) div 2;
var _y = obj_display.cam_h - _icone_h - 3;

// levou dano: treme para todos os lados
if (barra_treme > 0) {
    _x += irandom_range(-barra_forca, barra_forca);
    _y += irandom_range(-barra_forca, barra_forca);
}

// quadros da barra: 0 = contorno e marcas (sem fundo), 1 = vida, 2 = rastro
var _spr = spr_orange_boss_lifebar, _borda = 2;   // _borda = grossura do contorno no sprite
var _bx = _x + _icone_w, _by = _y + (_icone_h - sprite_get_height(_spr)) div 2;
var _w  = sprite_get_width(_spr) - _borda * 2, _h = sprite_get_height(_spr) - _borda * 2;
var _rastro = ceil(_w * vida_rastro / hp_max);
var _vida   = (hp > 0) ? max(_sobrepoe - _borda + 1, ceil(_w * hp / hp_max)) : 0;   // com vida, sempre sobra um pontinho fora do ícone

// o rastro é liso e no sprite vai 1 px menos para a direita: o -1 cobre a barra até o fim
if (_rastro > _vida) draw_sprite_part(_spr, 2, _borda + _vida - 1, _borda, _rastro - _vida, _h, _bx + _borda + _vida, _by + _borda);
if (_vida > 0) draw_sprite_part(_spr, 1, _borda, _borda, _vida, _h, _bx + _borda, _by + _borda);
draw_sprite(_spr, 0, _bx, _by);
draw_sprite(spr_orange_boss_icon, 0, _x, _y);   // por último: o ícone fica por cima da barra

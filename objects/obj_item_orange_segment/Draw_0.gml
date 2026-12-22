// flutuação só depois de parar; sempre em pixel inteiro
var _fy = saindo ? 0 : round(dsin(flut_t) * flut_amp);

// x, y é o centro do gomo: acha o canto do sprite (funciona com qualquer origem)
var _dx = floor(x) - (sprite_width  div 2) + sprite_get_xoffset(sprite_index);
var _dy = floor(y) - (sprite_height div 2) + sprite_get_yoffset(sprite_index) + _fy;

// contorno estático: o sprite todo numa cor só (COR_CONTORNO), 1 px para cada lado
gpu_set_fog(true, COR_CONTORNO, 0, 0);
draw_sprite(sprite_index, 0, _dx - 1, _dy);
draw_sprite(sprite_index, 0, _dx + 1, _dy);
draw_sprite(sprite_index, 0, _dx, _dy - 1);
draw_sprite(sprite_index, 0, _dx, _dy + 1);
gpu_set_fog(false, c_white, 0, 0);

// o gomo por cima
draw_sprite(sprite_index, 0, _dx, _dy);

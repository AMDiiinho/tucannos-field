// barrinha de energia logo abaixo da sombra (no Draw End: nada da sala passa na frente dela)
if (barra_tempo > 0) {
    var _bx = floor(x) - 9, _by = floor(y) + 4;
    var _alfa   = min(1, barra_tempo / BARRA_FADE);                    // fade out no finalzinho
    var _dentro = sprite_get_width(spr_player_energybar_small) - 2;    // a parte de dentro do contorno
    var _cheia  = (barra_mostrada >= energia_max);
    var _larg   = _cheia ? _dentro : min(_dentro - 1, ceil(barra_mostrada / energia_max * _dentro));

    // 1 = carregando, 2 = verde claro: cheia, ou esvaziando depois de um golpe de barra cheia
    var _quadro = (_cheia || (barra_mostrada > energia && golpe_forte)) ? 2 : 1;

    draw_sprite_ext(spr_player_energybar_small, 0, _bx, _by, 1, 1, 0, c_white, _alfa);
    if (brilho > 0) gpu_set_fog(true, c_white, 0, 0);                  // acabou de encher: pisca branco junto com ele
    if (_larg > 0) draw_sprite_part_ext(spr_player_energybar_small, _quadro, 1, 1, _larg, 2, _bx + 1, _by + 1, 1, 1, c_white, _alfa);
    if (brilho > 0) gpu_set_fog(false, c_white, 0, 0);
}

var _cam = view_camera[0];
var _w = camera_get_view_width(_cam);
var _h = camera_get_view_height(_cam);
var _m = 32; // quanto do lado de fora aparece em salas grandes

// parte do mesmo pixel em que o jogador é desenhado
var _px = floor(x);
var _py = floor(y);

var _cx = (room_width  <= _w) ? floor((room_width  - _w) / 2) : clamp(_px - (_w div 2), -_m, room_width  - _w + _m);
var _cy = (room_height <= _h) ? floor((room_height - _h) / 2) : clamp(_py - (_h div 2), -_m, room_height - _h + _m);

camera_set_view_pos(_cam, _cx, _cy);
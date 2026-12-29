// rodinha de energia ao lado da cabeça (no Draw End: nada da sala passa na frente dela)
// enche em sentido horário; cheia, os contornos ficam amarelo-alaranjados
if (barra_tempo > 0) {
    var _alfa  = min(1, barra_tempo / BARRA_FADE);        // fade out no finalzinho
    var _cheia = (barra_mostrada >= energia_max);
    var _wx = floor(x) + RODA_X, _wy = floor(y) + RODA_Y;
    var _total = array_length(roda_px);
    var _qtd   = _cheia ? _total : min(_total - 1, ceil(barra_mostrada / energia_max * _total));

    draw_sprite_ext(spr_player_energywheel, _cheia ? 2 : 0, _wx, _wy, 1, 1, 0, c_white, _alfa);
    if (brilho > 0) gpu_set_fog(true, c_white, 0, 0);     // acabou de encher: pisca branco junto com ele
    for (var _i = 0; _i < _qtd; _i++) {
        var _p = roda_px[_i];
        draw_sprite_part_ext(spr_player_energywheel, 1, _p[0], _p[1], 1, 1, _wx + _p[0], _wy + _p[1], 1, 1, c_white, _alfa);
    }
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
// ---------- sombra: some um pouco com a altura e avisa onde o pulão vai cair ----------
var _alto = clamp(z / ALTO_ALTURA, 0, 1);
var _sw = lerp(28, 20, _alto), _sh = lerp(9, 7, _alto);
var _mirando = (estado == "pulao" && fase >= 2);
var _cor = c_black;
if (_mirando && fase >= 3 && (tempo div 3) mod 2 == 0) _cor = make_color_rgb(150, 20, 20);   // travou: vai cair aqui
draw_set_alpha(_mirando ? 0.5 : 0.35);
draw_ellipse_color(x - _sw, y - 5 - _sh, x + _sw, y - 5 + _sh, _cor, _cor, false);
draw_set_alpha(1);

if (_mirando && fase < 4) exit;   // está fora da tela: só a sombra

// ---------- corpo e íris ----------
// amassada antes de pular, treme 1 px para os lados (nos pulinhos, só no finzinho)
var _treme = (fase == 0) && ((estado == "pulao" && tempo > 6) || (estado == "perseguir" && tempo > 8));
_treme = _treme || (estado == "tonta" && tonta_t - tempo < TONTA_AVISO);   // vai acordar
var _tx = _treme ? (((tempo div 2) mod 2 == 0) ? 1 : -1) : 0;

var _px = x + _tx;
var _py = round(y - z);

// estrelas da tontura: as da laranja pequena (spr_enemy_orange_stun) no dobro do tamanho, girando em volta da cabeça
var _estrelas = function(_px, _py, _frente) {
    for (var _i = 0; _i < 3; _i++) {
        var _a = (tempo * 5 + _i * 120) mod 360;
        if ((_a < 180) != _frente) continue;           // metade da volta passa por trás dela
        // quadros 0 a 5: clara, na frente; 6 a 11: escura, atrás (troca a cada 30 graus)
        draw_sprite(spr_orange_boss_stars, _a div 30, round(_px + dcos(_a) * 30), round(_py + dsin(_a) * 8));
    }
};
if (estado == "tonta") _estrelas(x, y - 72 * esc_y, false);

if (piscar > 0) gpu_set_fog(true, c_white, 0, 0);

if (estado == "rolar") {
    // bola girando, sem folhas; o quadro 6 é o olho de frente, por onde o giro começa
    var _n = sprite_get_number(spr_orange_boss_roll);
    var _q = (_n div 2 + floor(giro / (360 / _n))) mod _n;
    draw_sprite_ext(spr_orange_boss_roll, _q, _px, _py, esc_x * lado, esc_y, 0, c_white, 1);
}
else {
    draw_sprite_ext(spr_orange_boss, 0, _px, _py, esc_x, esc_y, 0, c_white, 1);

    // íris: o centro do buraco do olho fica 31 px acima dos pés; ela distorce junto com o corpo
    var _spr = spr_orange_boss_eye;
    draw_sprite_ext(_spr, 0,
        _px + (round(olho_x) - sprite_get_width(_spr)  / 2 + sprite_get_xoffset(_spr)) * esc_x,
        _py + (round(olho_y) - 31 - sprite_get_height(_spr) / 2 + sprite_get_yoffset(_spr)) * esc_y,
        esc_x, esc_y, 0, c_white, 1);
}

if (piscar > 0) gpu_set_fog(false, c_white, 0, 0);

if (estado == "tonta") _estrelas(x, y - 72 * esc_y, true);

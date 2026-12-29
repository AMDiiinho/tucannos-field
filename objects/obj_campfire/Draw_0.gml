if (brilho > 0) gpu_set_fog(true, c_white, 0, 0);
draw_self();
if (acesa) draw_sprite(spr_campfire_glow, luz, x, y);   // luz do fogo na lenha
if (brilho > 0) gpu_set_fog(false, c_white, 0, 0);

if (!acesa) {
    // brasa: troca a cor em degraus, sem misturar tons que não são da paleta
    var _t = brasa_t div BRASA_PASSO;
    var _n = array_length(BRASA_CORES);
    for (var _i = 0; _i < array_length(brasa_px); _i++) {
        var _px = brasa_px[_i];
        var _calor = dsin(_t * (11 + (_i * 5) mod 9) + _i * 137) * 0.7 + dsin(_t * 6) * 0.3;   // um ritmo de cada + um respiro geral
        var _cor   = clamp(floor((_calor + 1) / 2 * _n), 0, _n - 1);
        gpu_set_fog(true, BRASA_CORES[_cor], 0, 0);
        draw_sprite_part(sprite_index, 0, _px[0], _px[1], 1, 1, x - sprite_xoffset + _px[0], y - sprite_yoffset + _px[1]);
    }
    gpu_set_fog(false, c_white, 0, 0);
}

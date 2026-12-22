// Só DESENHA o HUD. Os valores de verdade (hp, energia) ficam no obj_player.
PISCAR_CHEIA    = 0.12;  // s que a energia pisca branco quando termina de encher
// ---------- ajustes ----------
VEL_BATIDA      = 400;   // pontos/s: a barra vermelha cai quase na hora
ATRASO_RASTRO   = 0.45;  // s que o rastro fica parado depois do dano
VEL_RASTRO      = 80;    // pontos/s: velocidade do rastro da vida
VEL_CURA        = 40;    // pontos/s: a cura enche devagar
ATRASO_RASTRO_E = 0.15;  // s que o rastro da energia fica parado
VEL_RASTRO_E    = 320;   // pontos/s: o rastro da energia some rápido

// ---------- posições (em pixels do jogo) ----------
hud_x = 6;               // canto de cima à esquerda do HUD na tela
hud_y = 4;

// cada peça, a partir de hud_x / hud_y (igual ao teu HUD montado)
ICONE_VIDA_X = 0;  ICONE_VIDA_Y = 4;
ICONE_EN_X   = 4;  ICONE_EN_Y   = 17;
MOLDURA_VIDA_X = 18; MOLDURA_VIDA_Y = 0;
MOLDURA_EN_X   = 18; MOLDURA_EN_Y   = 12;

// onde começa o preenchimento dentro de cada moldura, e a largura dele
DENTRO_X = 3; DENTRO_Y = 3;
HP_W = 64;
EN_W = 42;

// 1 pixel da GUI = 1 pixel da arte (sem viewports, usa o tamanho da room)
var _cam = view_camera[0];
if (view_enabled && _cam != -1) display_set_gui_size(camera_get_view_width(_cam), camera_get_view_height(_cam));
else display_set_gui_size(room_width, room_height);

// ---------- estado ----------
var _hp = 100, _en = 100;
if (instance_exists(obj_player)) { _hp = obj_player.hp; _en = obj_player.energia; }

vida_ultima   = _hp;   // valor do frame anterior, pra perceber quando houve dano
vida_mostrada = _hp;   // a barra vermelha
vida_rastro   = _hp;   // o rastro laranja
espera_rastro = 0;

en_ultima       = _en;
en_rastro       = _en; // o rastro verde escuro
espera_rastro_e = 0;

tremer     = 0;  // segundos de tremida restantes
tremer_amp = 0;  // em pixels
flash      = 0;  // segundos de piscar branco (vida)
flash_e    = 0;  // segundos de piscar branco (energia)

// ---------- funções ----------
/// largura em pixels inteiros; 1 de vida ainda aparece como 1 px
largura = function(_valor, _max, _w) {
    var _px = round(_valor / _max * _w);
    if (_valor > 0 && _px == 0) _px = 1;
    return _px;
}

/// rastro embaixo, barra cheia em cima, e a ponta brilhante no fim
desenhar_barra = function(_spr_rastro, _spr_cheia, _rastro, _valor, _max, _x, _y, _w, _piscar) {
    var _h  = sprite_get_height(_spr_cheia);
    var _tw = largura(_rastro, _max, _w);
    var _fw = largura(_valor,  _max, _w);

    if (_tw > 0) draw_sprite_part(_spr_rastro, 0, 0, 0, _tw, _h, _x, _y);

    if (_fw > 0) {
        if (_piscar) gpu_set_fog(true, c_white, 0, 1);    // desenha tudo branco
        draw_sprite_part(_spr_cheia, 0, 0, 0, _fw, _h, _x, _y);
        // a última coluna do sprite é a ponta brilhante: vai pro fim da parte cheia
        draw_sprite_part(_spr_cheia, 0, _w - 1, 0, 1, _h, _x + _fw - 1, _y);
        if (_piscar) gpu_set_fog(false, c_white, 0, 0);
    }
}

/// o player chama isso quando tenta atacar sem energia
tremer_sem_energia = function() {
    tremer = 0.2;
    tremer_amp = 1;
}
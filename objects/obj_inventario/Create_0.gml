// tela do inventário e do baú: TAB abre/fecha, ESC fecha, o jogo não pausa
aberto    = false;
bau       = noone;       // baú aberto (noone = só o inventário)
arrasta   = undefined;   // lista de onde o item está sendo arrastado (undefined = nada)
arrasta_i = -1;          // e o slot dele
alvo      = undefined;   // lista e slot embaixo do mouse
alvo_i    = -1;
mouse_gx  = 0;           // mouse em pixels da arte, na tela
mouse_gy  = 0;

// ---------- aparência ----------
SLOT       = 18;    // tamanho do quadrado
GAP        = 3;     // espaço entre eles
COLUNAS    = 3;     // do inventário
COLUNAS_BAU = 6;
MARGEM     = 12;    // distância da borda direita da tela (só inventário)
VAO        = 14;    // entre o inventário e o baú
FUNDO_A    = 0.75;  // opacidade do preto
COR_BORDA  = make_color_rgb(90, 90, 105);
BAU_ALCANCE = 70;   // o tucano se afastou mais que isso: o baú fecha

// painéis na tela, da esquerda para a direita: { nome, lista, colunas, px, py, larg, alt }
paineis = [];

novo_painel = function(_nome, _lista, _colunas) {
    var _linhas = ceil(array_length(_lista) / _colunas);
    return {
        nome : _nome, lista : _lista, colunas : _colunas, px : 0, py : 0,
        larg : _colunas * SLOT + (_colunas - 1) * GAP,
        alt  : _linhas  * SLOT + (_linhas  - 1) * GAP
    };
};

/// decide quais painéis aparecem e onde
montar = function() {
    var _w = obj_display.cam_w, _h = obj_display.cam_h;
    var _inv = novo_painel("INVENTÁRIO", global.inv, COLUNAS);

    if (instance_exists(bau)) {
        // os dois juntos no centro da tela: inventário à esquerda, baú à direita, alinhados pelo topo
        var _b = novo_painel("BAÚ", bau.slots, COLUNAS_BAU);
        _b.py   = (_h - _b.alt) div 2;
        _inv.px = (_w - (_inv.larg + VAO + _b.larg)) div 2;
        _b.px   = _inv.px + _inv.larg + VAO;
        _inv.py = _b.py;
        paineis = [_inv, _b];
    }
    else {
        _inv.px = _w - _inv.larg - MARGEM;
        _inv.py = (_h - _inv.alt) div 2;
        paineis = [_inv];
    }
};

fechar = function() {
    aberto  = false;
    bau     = noone;
    arrasta = undefined;
    paineis = [];
};

/// o obj_chest chama isso quando o jogador aperta E
alternar_bau = function(_bau) {
    var _mesmo = (aberto && bau == _bau);
    fechar();
    if (_mesmo) return;
    aberto = true;
    bau    = _bau;
    montar();
};

slot_x = function(_p, _i) { return _p.px + (_i mod _p.colunas) * (SLOT + GAP); };
slot_y = function(_p, _i) { return _p.py + (_i div _p.colunas) * (SLOT + GAP); };

/// guarda em alvo / alvo_i o slot embaixo do mouse
achar_alvo = function() {
    alvo   = undefined;
    alvo_i = -1;
    for (var _k = 0; _k < array_length(paineis); _k++) {
        var _p = paineis[_k];
        for (var _i = 0; _i < array_length(_p.lista); _i++) {
            var _x = slot_x(_p, _i), _y = slot_y(_p, _i);
            if (mouse_gx >= _x && mouse_gx < _x + SLOT && mouse_gy >= _y && mouse_gy < _y + SLOT) {
                alvo   = _p.lista;
                alvo_i = _i;
                return;
            }
        }
    }
};

/// o mouse está fora de todos os painéis? (o vão entre o inventário e o baú conta como dentro)
mouse_fora = function() {
    var _p1 = paineis[0], _p2 = paineis[array_length(paineis) - 1];
    return mouse_gx < _p1.px - GAP || mouse_gx >= _p2.px + _p2.larg + GAP
        || mouse_gy < _p2.py - 10  || mouse_gy >= _p2.py + _p2.alt  + GAP;
};

// letras das labels em pixel art, linha por linha
LETRAS = {
    A : ["010", "101", "111", "101", "101"], B : ["110", "101", "110", "101", "110"],
    E : ["111", "100", "110", "100", "111"], I : ["1", "1", "1", "1", "1"],
    N : ["1001", "1101", "1011", "1001", "1001"], O : ["111", "101", "101", "101", "111"],
    R : ["110", "101", "110", "101", "101"], T : ["111", "010", "010", "010", "010"],
    U : ["101", "101", "101", "101", "111"], V : ["101", "101", "101", "101", "010"]
};

/// texto em pixel art (só as letras de LETRAS, mais Á e Ú)
texto = function(_txt, _x, _y, _cor) {
    for (var _c = 1; _c <= string_length(_txt); _c++) {
        var _l = string_char_at(_txt, _c);
        var _acento = (_l == "Á" || _l == "Ú");
        if (_l == "Á") _l = "A";
        if (_l == "Ú") _l = "U";

        var _g = LETRAS[$ _l];
        var _w = string_length(_g[0]);
        for (var _j = 0; _j < 5; _j++) {
            for (var _i = 0; _i < _w; _i++) {
                if (string_char_at(_g[_j], _i + 1) == "1") ret(_x + _i, _y + _j, 1, 1, _cor, 1);
            }
        }
        if (_acento) { ret(_x + 1, _y - 2, 1, 1, _cor, 1); ret(_x + 2, _y - 3, 1, 1, _cor, 1); }
        _x += _w + 1;
    }
};

// números em pixel art 3x5 (cada dígito = 15 pontos, linha por linha)
DIGITOS = [
    "111101101101111", "010110010010111", "111001111100111", "111001111001111", "101101111001001",
    "111100111001111", "111100111101111", "111001001001001", "111101111101111", "111101111001111"
];

/// retângulo cheio, exato no pixel
ret = function(_x, _y, _w, _h, _cor, _a) {
    draw_primitive_begin(pr_trianglestrip);
    draw_vertex_color(_x,      _y,      _cor, _a);
    draw_vertex_color(_x + _w, _y,      _cor, _a);
    draw_vertex_color(_x,      _y + _h, _cor, _a);
    draw_vertex_color(_x + _w, _y + _h, _cor, _a);
    draw_primitive_end();
};

/// número alinhado à direita: _xd = borda direita, _y = topo
numero = function(_n, _xd, _y, _cor) {
    var _txt = string(_n);
    var _x   = _xd - (string_length(_txt) * 4 - 1);
    for (var _c = 1; _c <= string_length(_txt); _c++) {
        var _d = DIGITOS[real(string_char_at(_txt, _c))];
        for (var _p = 0; _p < 15; _p++) {
            if (string_char_at(_d, _p + 1) == "1") ret(_x + (_p mod 3), _y + (_p div 3), 1, 1, _cor, 1);
        }
        _x += 4;
    }
};

/// ícone centralizado em (_cx, _cy) + contador no canto do slot
desenhar_item = function(_s, _cx, _cy) {
    var _spr = global.inv_tipos[$ _s.tipo].sprite;
    var _x = floor(_cx) - (sprite_get_width(_spr)  div 2) + sprite_get_xoffset(_spr);
    var _y = floor(_cy) - (sprite_get_height(_spr) div 2) + sprite_get_yoffset(_spr);

    // contorno, igual ao do item no chão (cor: COR_CONTORNO, no scr_inventario)
    gpu_set_fog(true, COR_CONTORNO, 0, 0);
    draw_sprite(_spr, 0, _x - 1, _y);
    draw_sprite(_spr, 0, _x + 1, _y);
    draw_sprite(_spr, 0, _x, _y - 1);
    draw_sprite(_spr, 0, _x, _y + 1);
    gpu_set_fog(false, c_white, 0, 0);

    draw_sprite(_spr, 0, _x, _y);

    // contador branco com sombra preta, para ler em cima do ícone
    var _nx = floor(_cx) + SLOT div 2 - 2;
    var _ny = floor(_cy) + SLOT div 2 - 7;
    numero(_s.qtd, _nx + 1, _ny,     c_black);
    numero(_s.qtd, _nx - 1, _ny,     c_black);
    numero(_s.qtd, _nx,     _ny + 1, c_black);
    numero(_s.qtd, _nx,     _ny - 1, c_black);
    numero(_s.qtd, _nx,     _ny,     c_white);
};

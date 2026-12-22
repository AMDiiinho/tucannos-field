if (!aberto) exit;

for (var _k = 0; _k < array_length(paineis); _k++) {
    var _p = paineis[_k];

    // label com sombra preta
    texto(_p.nome, _p.px + 1, _p.py - 8, c_black);
    texto(_p.nome, _p.px,     _p.py - 9, c_white);

    for (var _i = 0; _i < array_length(_p.lista); _i++) {
        var _x = slot_x(_p, _i), _y = slot_y(_p, _i);
        ret(_x, _y, SLOT, SLOT, c_black, FUNDO_A);

        // borda cinza (branca no slot embaixo do mouse): sem ela o slot some em fundo preto
        var _cor = (_p.lista == alvo && _i == alvo_i) ? c_white : COR_BORDA;
        ret(_x,            _y,            SLOT, 1, _cor, 1);
        ret(_x,            _y + SLOT - 1, SLOT, 1, _cor, 1);
        ret(_x,            _y + 1,        1, SLOT - 2, _cor, 1);
        ret(_x + SLOT - 1, _y + 1,        1, SLOT - 2, _cor, 1);

        // o item arrastado sai do slot e segue o mouse
        var _arrastando = (_p.lista == arrasta && _i == arrasta_i);
        if (!_arrastando && _p.lista[_i] != undefined) desenhar_item(_p.lista[_i], _x + SLOT div 2, _y + SLOT div 2);
    }
}

if (arrasta != undefined && arrasta[arrasta_i] != undefined) desenhar_item(arrasta[arrasta_i], mouse_gx, mouse_gy);

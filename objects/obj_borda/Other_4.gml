// moldura de folhas em volta da sala: monta sozinha a partir da camada de paredes,
// em qualquer lado e com qualquer largura de saída (é só deixar a abertura vazia na camada Walls)
var _t = 16;          // tamanho do tile
var _alcance = 3;     // quantos tiles a grama da saída avança para fora da sala

tm   = layer_tilemap_get_id("Walls");
cols = tilemap_get_width(tm);
rows = tilemap_get_height(tm);

// tem parede nessa célula?
parede = function(_cx, _cy) {
    if (_cx < 0 || _cy < 0 || _cx >= cols || _cy >= rows) return false;
    return tile_get_index(tilemap_get(tm, _cx, _cy)) > 0;
}

// chão: atrás do jogador | emenda e folhas: na frente dele, como as paredes
var _chao   = layer_create(layer_get_depth(layer_get_id("Floor")) + 1, "BordaChao");
var _emenda = layer_create(layer_get_depth(layer_get_id("Walls")) - 1, "BordaEmenda");
var _folhas = layer_create(layer_get_depth(layer_get_id("Walls")) - 2, "BordaFolhas");

peca = function(_camada, _frame, _x, _y) {
    var _s = layer_sprite_create(_camada, _x, _y, spr_borda);
    layer_sprite_speed(_s, 0);
    layer_sprite_index(_s, _frame);
}

var _w = cols * _t;
var _h = rows * _t;

// em cima (_lado 0) e embaixo (_lado 1)
for (var _lado = 0; _lado < 2; _lado++) {
    var _cy = (_lado == 0) ? 0 : rows - 1;
    for (var _i = 0; _i < cols; _i++) {
        var _x = _i * _t;
        if (parede(_i, _cy)) {
            peca(_chao, _lado, _x, (_lado == 0) ? -_t : _h);
            if (_lado == 1) peca(_emenda, 19, _x, _h - _t);   // esconde o risco no fim da parede
            continue;
        }
        var _esq = parede(_i - 1, _cy);
        var _dir = parede(_i + 1, _cy);
        // embaixo as folhas começam um tile antes, sobre a frente escura da parede
        for (var _k = -_lado; _k < _alcance; _k++) {
            var _y = (_lado == 0) ? -_t * (_k + 1) : _h + _t * _k;
            if (_k >= 0) peca(_chao, 8, _x, _y);
            if (_esq) { peca(_folhas, 13, _x - _t, _y); peca(_folhas,  9, _x, _y); }
            if (_dir) { peca(_folhas, 14, _x + _t, _y); peca(_folhas, 10, _x, _y); }
        }
        // liga o claro da parede de cima ao da saída
        if (_lado == 0) {
            if (_esq) peca(_folhas, 20, _x - _t, 0);
            if (_dir) peca(_folhas, 21, _x + _t, 0);
        }
    }
}

// esquerda (_lado 0) e direita (_lado 1)
for (var _lado = 0; _lado < 2; _lado++) {
    var _cx = (_lado == 0) ? 0 : cols - 1;
    for (var _j = 0; _j < rows; _j++) {
        var _y = _j * _t;
        if (parede(_cx, _j)) {
            // a última linha fica ao lado da frente escura da parede de baixo
            peca(_chao, ((_j == rows - 1) ? 17 : 2) + _lado, (_lado == 0) ? -_t : _w, _y);
            continue;
        }
        for (var _k = 0; _k < _alcance; _k++) {
            var _x = (_lado == 0) ? -_t * (_k + 1) : _w + _t * _k;
            peca(_chao, 8, _x, _y);
            if (parede(_cx, _j - 1)) { peca(_folhas, 15, _x, _y - _t); peca(_folhas, 11, _x, _y); }
            if (parede(_cx, _j + 1)) { peca(_folhas, 16, _x, _y + _t); peca(_folhas, 12, _x, _y); }
        }
    }
}

// cantos
peca(_chao, 4, -_t, -_t);
peca(_chao, 5,  _w, -_t);
peca(_chao, 6, -_t,  _h);
peca(_chao, 7,  _w,  _h);

// muros de pedra (ts_stone_walls): quem passa atrás fica coberto, quem passa na frente aparece por cima
// cada tile vai para uma camada com a profundidade da base do muro (a linha onde ele toca o chão)
// no End Step, tucano, inimigos e itens usam a posição dos pés do mesmo jeito
tem_muro = false;

// tiles que ficam sempre no chão: sombras e pedrinhas (posição na folha = coluna + linha * 10)
var _no_chao = [22, 23, 24, 51, 52, 53, 54, 55, 71, 72, 73, 74, 75, 76, 86, 87, 88, 89, 92, 93, 97, 98];

var _camadas = {};          // uma por linha de base
var _pedra = {};            // onde tem muro de pedra, em tiles da sala
var _todas = layer_get_all();
for (var _l = 0; _l < array_length(_todas); _l++) {
    var _tm = layer_tilemap_get_id(_todas[_l]);
    if (_tm == -1 || tilemap_get_tileset(_tm) != ts_stone_walls) continue;

    var _cols = tilemap_get_width(_tm), _rows = tilemap_get_height(_tm);
    var _alt  = tilemap_get_tile_height(_tm);
    var _eh_muro = method({ tm: _tm, rows: _rows, no_chao: _no_chao }, function(_cx, _cy) {
        if (_cy >= rows) return false;
        var _i = tile_get_index(tilemap_get(tm, _cx, _cy));
        return _i > 0 && !array_contains(no_chao, _i);
    });

    // de cima para baixo: a linha de baixo ainda está inteira quando é consultada
    for (var _cy = 0; _cy < _rows; _cy++) {
        for (var _cx = 0; _cx < _cols; _cx++) {
            if (!_eh_muro(_cx, _cy)) continue;

            // o muro tem 1 tile de altura: se ele continua embaixo, a base desta parte está lá
            var _base = tilemap_get_y(_tm) + (_cy + (_eh_muro(_cx, _cy + 1) ? 2 : 1)) * _alt;
            var _nome = "Muro" + string(_base);
            if (_camadas[$ _nome] == undefined) {
                _camadas[$ _nome] = layer_tilemap_create(layer_create(-_base, _nome), tilemap_get_x(_tm), tilemap_get_y(_tm), ts_stone_walls, _cols, _rows);
            }
            tilemap_set(_camadas[$ _nome], tilemap_get(_tm, _cx, _cy), _cx, _cy);
            tilemap_set(_tm, 0, _cx, _cy);
            _pedra[$ string((tilemap_get_x(_tm) div 16) + _cx) + "," + string((tilemap_get_y(_tm) div 16) + _cy)] = true;
            tem_muro = true;
        }
    }
}

// colisões de pedra: pelo menos metade dos tiles que o obj_wall ocupa tem muro de pedra
// (os tiros das macieiras passam por cima dessas e quebram nas outras)
with (obj_wall) {
    var _n = 0, _com = 0;
    for (var _y = floor(bbox_top / 16); _y * 16 < bbox_bottom; _y++) {
        for (var _x = floor(bbox_left / 16); _x * 16 < bbox_right; _x++) {
            _n++;
            if (_pedra[$ string(_x) + "," + string(_y)] != undefined) _com++;
        }
    }
    de_pedra = (_com > 0 && _com * 2 >= _n);
}

// sala sem muro: o tucano vem com a profundidade da última sala, então volta para a camada normal
if (!tem_muro && instance_exists(obj_player) && layer_exists("Instances")) obj_player.layer = layer_get_id("Instances");

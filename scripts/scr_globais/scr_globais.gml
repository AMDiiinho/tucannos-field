randomise();   // sorteia uma semente nova a cada execução (senão os random se repetem sempre)

global.grade_ia = -1;

// célula livre mais próxima de um ponto (para o caminho não falhar perto de paredes)
function ia_celula_livre(_x, _y) {
    var _c  = 4;
    var _cx = floor(_x / _c);
    var _cy = floor(_y / _c);
    for (var _r = 0; _r <= 5; _r++) {
        for (var _i = -_r; _i <= _r; _i++) {
            for (var _j = -_r; _j <= _r; _j++) {
                if (max(abs(_i), abs(_j)) != _r) continue;   // só a "borda" do quadrado
                if (mp_grid_get_cell(global.grade_ia, _cx + _i, _cy + _j) == 0) {
                    return [(_cx + _i) * _c + _c / 2, (_cy + _j) * _c + _c / 2];
                }
            }
        }
    }
    return undefined;
}

// a laranja consegue ir em linha reta de A até B? (usa a grade, que já considera o corpo dela)
function ia_linha_livre(_x1, _y1, _x2, _y2) {
    var _passos = ceil(point_distance(_x1, _y1, _x2, _y2) / 2);
    for (var _k = 2; _k <= _passos; _k++) {   // ignora os 2 primeiros px (pode estar colada numa parede)
        var _t  = _k / _passos;
        var _px = lerp(_x1, _x2, _t);
        var _py = lerp(_y1, _y2, _t);
        if (mp_grid_get_cell(global.grade_ia, floor(_px / 4), floor(_py / 4)) == -1) return false;
    }
    return true;
}

global.trocando_sala = false;
global.spawn_x = undefined;
global.spawn_y = undefined;
global.itens = {};   // o que o jogador carrega: global.itens.panela = true
global.flags = {};   // o que já aconteceu no mundo

function tem_item(_id) { return variable_struct_exists(global.itens, _id) && global.itens[$ _id]; }
function flag(_id)     { return variable_struct_exists(global.flags, _id) && global.flags[$ _id]; }
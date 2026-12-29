// ---------- INVENTÁRIO (só a lógica; quem desenha é o obj_inventario) ----------

#macro INV_SLOTS 9
#macro BAU_SLOTS 36   // 6x6
#macro COR_CONTORNO c_black   // contorno dos itens, no chão e nos slots (c_white = branco)
#macro BAU_TESTE true  // só para testar: baús já começam com itens. Troque para false depois

// todos os tipos de item que cabem no inventário
// maximo = quantos o jogador pode carregar daquele tipo, no total
global.inv_tipos = {
    gomo_laranja : { sprite : spr_item_orange_segment, objeto : obj_item_orange_segment, maximo : 20 },
    semente      : { sprite : spr_item_seeds,          objeto : obj_item_seeds,          maximo : 20 }
};

// cada slot é undefined (vazio) ou { tipo, qtd }
global.inv = array_create(INV_SLOTS, undefined);

// conteúdo de cada baú do mundo (chave = bau_id): continua lá quando o jogador troca de sala
global.baus = {};

/// quantos itens desse tipo o jogador carrega, somando todos os slots
function inv_contar(_tipo) {
    var _total = 0;
    for (var _i = 0; _i < INV_SLOTS; _i++) {
        var _s = global.inv[_i];
        if (_s != undefined && _s.tipo == _tipo) _total += _s.qtd;
    }
    return _total;
}

/// cabe mais um desse tipo?
function inv_cabe(_tipo) {
    if (inv_contar(_tipo) >= global.inv_tipos[$ _tipo].maximo) return false;
    for (var _i = 0; _i < INV_SLOTS; _i++) {
        var _s = global.inv[_i];
        if (_s == undefined || _s.tipo == _tipo) return true;
    }
    return false;
}

/// tenta guardar; devolve quantos couberam (0 = não coube nada)
function inv_adicionar(_tipo, _qtd = 1) {
    _qtd = min(_qtd, global.inv_tipos[$ _tipo].maximo - inv_contar(_tipo));
    if (_qtd <= 0) return 0;

    // já tem um slot desse tipo? soma nele
    for (var _i = 0; _i < INV_SLOTS; _i++) {
        var _s = global.inv[_i];
        if (_s != undefined && _s.tipo == _tipo) { _s.qtd += _qtd; return _qtd; }
    }
    // senão, usa o primeiro slot vazio
    for (var _i = 0; _i < INV_SLOTS; _i++) {
        if (global.inv[_i] == undefined) {
            global.inv[_i] = { tipo : _tipo, qtd : _qtd };
            return _qtd;
        }
    }
    return 0;   // todos os slots ocupados
}

/// move o slot _a da lista _de para o slot _b da lista _para (as listas são global.inv ou os slots de um baú)
/// vazio ou mesmo tipo: move o que couber; tipo diferente: troca de lugar
function inv_mover(_de, _a, _para, _b) {
    if (_de == _para && _a == _b) return;
    var _sa = _de[_a];
    var _sb = _para[_b];
    if (_sa == undefined) return;

    var _entra = (_para == global.inv && _de != global.inv);   // do baú para o jogador
    var _sai   = (_de == global.inv && _para != global.inv);   // do jogador para o baú
    var _max_a = global.inv_tipos[$ _sa.tipo].maximo;

    if (_sb == undefined || _sb.tipo == _sa.tipo) {
        var _cabe = _max_a - ((_sb == undefined) ? 0 : _sb.qtd);
        if (_entra) _cabe = min(_cabe, _max_a - inv_contar(_sa.tipo));   // limite que o jogador carrega
        var _q = min(_sa.qtd, _cabe);
        if (_q <= 0) return;

        if (_sb == undefined) _para[@ _b] = { tipo : _sa.tipo, qtd : _q };
        else _sb.qtd += _q;

        _sa.qtd -= _q;
        if (_sa.qtd <= 0) _de[@ _a] = undefined;
        return;
    }

    // tipos diferentes: só troca se não passar do limite do jogador
    if (_entra && inv_contar(_sa.tipo) + _sa.qtd > _max_a) return;
    if (_sai   && inv_contar(_sb.tipo) + _sb.qtd > global.inv_tipos[$ _sb.tipo].maximo) return;
    _de[@ _a]   = _sb;
    _para[@ _b] = _sa;
}

/// Ctrl + clique: manda o slot inteiro para a outra lista (primeiro junta, depois usa slots vazios)
function inv_mover_rapido(_de, _a, _para) {
    var _n = array_length(_para);
    for (var _volta = 0; _volta < 2; _volta++) {
        for (var _b = 0; _b < _n; _b++) {
            var _sa = _de[_a];
            if (_sa == undefined) return;
            var _sb = _para[_b];
            if (_volta == 0) { if (_sb != undefined && _sb.tipo == _sa.tipo) inv_mover(_de, _a, _para, _b); }
            else if (_sb == undefined) inv_mover(_de, _a, _para, _b);
        }
    }
}

/// joga no chão tudo que está no slot, na direção dada
function inv_dropar(_lista, _i, _dir) {
    var _s = _lista[_i];
    if (_s == undefined || !instance_exists(obj_player)) return;

    var _obj = global.inv_tipos[$ _s.tipo].objeto;
    repeat (_s.qtd) {
        var _item = instance_create_depth(obj_player.x, obj_player.y - 8, obj_player.depth, _obj);
        var _dist = _item.RAIO_IMA + random_range(6, 18);   // sempre cai fora do raio de coleta
        var _base = _dir + random_range(-25, 25);

        // parede no caminho? abre o ângulo para os lados até achar uma direção livre
        var _melhor = _base, _melhor_livre = -1;
        for (var _a = 0; _a <= 180; _a += 15) {
            var _l1 = _item.espaco_livre(_base + _a, _dist);
            if (_l1 > _melhor_livre) { _melhor_livre = _l1; _melhor = _base + _a; }
            var _l2 = _item.espaco_livre(_base - _a, _dist);
            if (_l2 > _melhor_livre) { _melhor_livre = _l2; _melhor = _base - _a; }
            if (_melhor_livre >= _dist) break;
        }

        _item.saida_dir  = _melhor;
        _item.saida_dist = min(_dist, _melhor_livre);
        _item.saida_vel  = _item.saida_dist * 0.12;
        _item.espera     = _item.ESPERA_DROP;
    }
    _lista[@ _i] = undefined;
}

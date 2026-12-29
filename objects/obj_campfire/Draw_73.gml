// fumaça no Draw End: passa na frente do tucano e das árvores
for (var _i = 0; _i < array_length(fumaca); _i++) {
    var _f = fumaca[_i];
    var _k = _f.t / _f.vida;                                 // 0 = nasceu, 1 = sumiu
    var _q = min(_f.maximo, floor(power(_k, 0.7) * 6));      // cresce rápido no começo
    var _a = FUMACA_ALFA * ((_k < 0.45) ? 1 : ((_k < 0.7) ? 0.7 : 0.45));   // some em degraus
    draw_sprite_ext(spr_campfire_smoke, _q, floor(_f.x), floor(_f.y), 1, 1, 0, c_white, _a);
}

event_inherited();   // aviso "E"

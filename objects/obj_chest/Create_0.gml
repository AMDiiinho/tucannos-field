event_inherited();

// centro do sprite, qualquer que seja a origem dele
centro_dx = sprite_width  / 2 - sprite_xoffset;
centro_dy = sprite_height / 2 - sprite_yoffset;
alcance_x = 40;
alcance_y = 40;
tecla_no_objeto = true;   // o aviso "E" aparece acima do baú

// cada baú tem o próprio conteúdo, guardado pela sala e posição dele
bau_id = room_get_name(room) + "_" + string(xstart) + "_" + string(ystart);
if (!variable_struct_exists(global.baus, bau_id)) {
    var _novo = array_create(BAU_SLOTS, undefined);
    if (BAU_TESTE) {
        _novo[0] = { tipo : "gomo_laranja", qtd : 20 };
        _novo[1] = { tipo : "gomo_laranja", qtd : 8 };
        _novo[2] = { tipo : "semente",      qtd : 20 };
        _novo[3] = { tipo : "semente",      qtd : 12 };
    }
    global.baus[$ bau_id] = _novo;
}
slots = global.baus[$ bau_id];

interagir = function() { obj_inventario.alternar_bau(id); };

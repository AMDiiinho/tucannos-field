event_inherited();
item_id = "";    // cada item filho define o seu

interagir = function() {
    global.itens[$ item_id] = true;                // vai pro inventário
    global.flags[$ "pegou_" + item_id] = true;     // nunca mais aparece no chão
    instance_destroy();
};
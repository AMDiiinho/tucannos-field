event_inherited();   // aviso "E" e interação

// quem está com os pés mais embaixo na tela aparece na frente
if (instance_exists(obj_player)) {
    var _base = y - sprite_yoffset + sprite_height;   // parte de baixo do baú
    depth = obj_player.depth + ((obj_player.y >= _base) ? 1 : -1);
}

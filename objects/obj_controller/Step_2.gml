// sala com muro de pedra: quem tem os pés mais embaixo na tela aparece na frente
if (tem_muro) {
    with (obj_player)       depth = -y;
    with (obj_enemy_orange) depth = -y;
    with (obj_enemy_apple)  depth = -y;
    with (obj_enemy_apple_shot)    depth = -room_height - 5;   // voa por cima dos muros
    with (obj_item_orange_segment) depth = -(y + 6);   // x, y é o centro dele
    with (obj_chest)        depth = -(y - sprite_yoffset + sprite_height);
    with (obj_orange_boss)  depth = (z > 20) ? -room_height - 10 : -y;   // no ar, por cima de tudo
}

if (perto) {
    var f = (current_time div 300) mod 2;
    if (tecla_no_objeto) draw_sprite(spr_e_key, f, floor(x + centro_dx), floor(y - sprite_yoffset) - 3);
    else draw_sprite(spr_e_key, f, obj_player.x, obj_player.y - altura_tecla);
}
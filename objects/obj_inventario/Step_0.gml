if (keyboard_check_pressed(vk_tab)) { if (aberto) fechar(); else aberto = true; }
if (keyboard_check_pressed(vk_escape)) fechar();
if (!aberto || !instance_exists(obj_display)) exit;

// baú aberto: fecha se ele sumiu (trocou de sala) ou se o tucano se afastou
if (bau != noone) {
    if (!instance_exists(bau) || !instance_exists(obj_player)
        || point_distance(obj_player.x, obj_player.y, bau.x + bau.centro_dx, bau.y + bau.centro_dy) > BAU_ALCANCE) {
        fechar();
        exit;
    }
}
montar();

// mouse da janela -> pixels da arte (mesma conta do Post Draw do obj_display)
var _d = obj_display;
mouse_gx = (window_mouse_get_x() - floor((window_get_width()  - _d.cam_w * _d.escala) / 2)) / _d.escala;
mouse_gy = (window_mouse_get_y() - floor((window_get_height() - _d.cam_h * _d.escala) / 2)) / _d.escala;
achar_alvo();

// clicou num slot com item
if (mouse_check_button_pressed(mb_left)) {
    arrasta = undefined;
    if (alvo_i != -1 && alvo[alvo_i] != undefined) {
        if (bau != noone && keyboard_check(vk_control)) {
            // Ctrl + clique: vai direto para o outro lado
            inv_mover_rapido(alvo, alvo_i, (alvo == global.inv) ? bau.slots : global.inv);
        }
        else {
            arrasta   = alvo;
            arrasta_i = alvo_i;
        }
    }
}

// soltou
if (arrasta != undefined && !mouse_check_button(mb_left)) {
    if (alvo_i != -1) inv_mover(arrasta, arrasta_i, alvo, alvo_i);
    else if (mouse_fora() && instance_exists(obj_player)) {
        // joga do tucano para o lado em que o mouse está
        var _cam = view_camera[0];
        var _px  = obj_player.x - camera_get_view_x(_cam);
        var _py  = obj_player.y - 8 - camera_get_view_y(_cam);
        inv_dropar(arrasta, arrasta_i, point_direction(_px, _py, mouse_gx, mouse_gy));
    }
    // no vão entre os slots: o item volta para o lugar dele
    arrasta = undefined;
}

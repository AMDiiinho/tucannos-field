alvo_w = 432;   // sala 368 + 2 tiles de cada lado (mínimo)
alvo_h = 320;   // sala 288 + 1 tile em cima e embaixo (mínimo)
escala = 1;
cam_w = alvo_w;
cam_h = alvo_h;
ultimo_ww = -1;
ultimo_wh = -1;
application_surface_draw_enable(false);

// tela do inventário: uma só para o jogo todo (é persistente)
if (!instance_exists(obj_inventario)) instance_create_depth(0, 0, -10000, obj_inventario);

// janela com a altura máxima que cabe acima da barra de tarefas
var _h = display_get_height() - 99;                        // 1080 - 99 = 981
var _w = min(display_get_width() - 40, round(_h * 1.39));  // proporção da sua janela (1366x981)

window_set_size(_w, _h);
window_set_min_width(alvo_w * 2);
window_set_min_height(alvo_h * 2);

// posiciona no quadro seguinte: centralizada na horizontal, colada no topo
call_later(1, time_source_units_frames, function() {
    window_set_position((display_get_width() - window_get_width()) div 2, 31);
});
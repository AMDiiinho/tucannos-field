var _ww = window_get_width();
var _wh = window_get_height();

// recalcula escala e câmera só quando a janela muda de tamanho
if (_ww != ultimo_ww || _wh != ultimo_wh) {
    ultimo_ww = _ww;
    ultimo_wh = _wh;

    escala = max(1, floor(min(_ww / alvo_w, _wh / alvo_h)));
    cam_w  = ceil(_ww / escala);
    cam_h  = ceil(_wh / escala);

    surface_resize(application_surface, cam_w, cam_h);
}

// aplica todo quadro (também vale ao trocar de sala)
camera_set_view_size(view_camera[0], cam_w, cam_h);
view_wport[0] = cam_w;
view_hport[0] = cam_h;
// devolve a câmera para o lugar de antes da tremida
if (tremeu) camera_set_view_pos(view_camera[0], base_x, base_y);
tremeu   = false;
shake_ox = 0;
shake_oy = 0;

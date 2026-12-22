if (espera > 0) espera--;

if (saindo) {
    // voa para fora da laranja em passos inteiros, freando
    saida_ax += lengthdir_x(saida_vel, saida_dir);
    saida_ay += lengthdir_y(saida_vel, saida_dir);
    while (abs(saida_ax) >= 1) {
        var _sx = sign(saida_ax);
        saida_ax -= _sx;
        if (!bate_parede(x + _sx, y)) x += _sx; else { saida_ax = 0; break; }
    }
    while (abs(saida_ay) >= 1) {
        var _sy = sign(saida_ay);
        saida_ay -= _sy;
        if (!bate_parede(x, y + _sy)) y += _sy; else { saida_ay = 0; break; }
    }
    saida_vel *= 0.88;
    if (saida_vel < 0.15) saindo = false;   // parou: começa a flutuar
}
else if (!sugando) {
    flut_t = (flut_t + flut_vel) mod 360;
}

// coleta (só depois de parar no chão)
if (!saindo && instance_exists(obj_player)) {
    var _px   = obj_player.x;
    var _py   = obj_player.y - 8;   // centro do corpo
    var _dist = point_distance(x, y, _px, _py);

    if (espera > 0) {
        // acabou de ser jogado fora: ainda não pode ser pego
    }
    else if (sugando) {
        // acelera na direção do tucano, seguindo ele se ele andar
        suga_vel = min(suga_vel + SUGA_ACEL, SUGA_MAX);
        var _passo = min(suga_vel, _dist);
        var _dir   = point_direction(x, y, _px, _py);
        x += lengthdir_x(_passo, _dir);
        y += lengthdir_y(_passo, _dir);

        if (_dist - _passo <= RAIO_COLETA) {
            if (inv_adicionar(tipo) > 0) instance_destroy();
            else sugando = false;   // encheu no meio do caminho: fica no chão
        }
    }
    else if (_dist <= RAIO_IMA && inv_cabe(tipo)) {
        sugando  = true;
        suga_vel = 0;
    }
}

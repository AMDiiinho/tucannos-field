if (piscar > 0) piscar--;
if (hitstop > 0) { hitstop--; exit; }
if (!instance_exists(obj_player)) exit;

var _p = obj_player;
tempo++;
esc_ax = 1;
esc_ay = 1;

switch (estado) {

    // ===== ESTADO BASE: vai atrás do tucano pulando =====
    case "perseguir":
        switch (fase) {
            case 0:   // agacha
                esc_ax = 1.18; esc_ay = 0.78;
                if (tempo >= PULO_PREP) {
                    var _dir  = point_direction(x, y, _p.x, _p.y);
                    var _dist = min(PULO_DIST, point_distance(x, y, _p.x, _p.y));
                    de_x = x; de_y = y;
                    para_x = x + lengthdir_x(_dist, _dir);
                    para_y = y + lengthdir_y(_dist, _dir);
                    proxima_fase();
                }
                break;
            case 1:   // no ar
                var _k = tempo / PULO_AR;
                var _estica = abs(dcos(_k * 180));   // subindo e descendo estica; no topo fica redonda
                esc_ax = 1 - 0.14 * _estica;
                esc_ay = 1 + 0.2 * _estica;
                z = dsin(_k * 180) * PULO_ALTURA;
                mover_para(lerp(de_x, para_x, _k), lerp(de_y, para_y, _k));
                if (tempo >= PULO_AR) {
                    z = 0;
                    esc_x = 1.25; esc_y = 0.72; esc_vx = 0; esc_vy = 0;
                    tremer_tela(TREME_PULO);
                    proxima_fase();
                }
                break;
            case 2:   // caiu: respira
                if (tempo >= PULO_POUSO) {
                    pulos--;
                    if (pulos <= 0) escolher_ataque();
                    else { fase = 0; tempo = 0; }
                }
                break;
        }
        if (z < 10 && encosta_player()) machucar(DANO_TOQUE);
        break;

    // ===== PULÃO: sobe, mira com a sombra e cai em cima do tucano =====
    case "pulao":
        switch (fase) {
            case 0:   // aviso: agacha bastante
                esc_ax = 1.22; esc_ay = 0.72;
                if (tempo >= ALTO_PREP) proxima_fase();
                break;
            case 1:   // sobe
                esc_ax = 0.86; esc_ay = 1.18;
                z = ALTO_ALTURA * power(tempo / ALTO_SUBIR, 2);
                if (tempo >= ALTO_SUBIR) proxima_fase();
                break;
            case 2:   // a sombra persegue
                z = ALTO_ALTURA;
                var _d = point_distance(x, y, _p.x, _p.y);
                if (_d > 1) {
                    // guarda a fração do passo para andar sempre em pixels inteiros
                    var _v   = min(ALTO_MIRA_VEL, _d);
                    var _dir = point_direction(x, y, _p.x, _p.y);
                    rola_ax += lengthdir_x(_v, _dir);
                    rola_ay += lengthdir_y(_v, _dir);
                    var _ix = (rola_ax > 0) ? floor(rola_ax) : ceil(rola_ax);
                    var _iy = (rola_ay > 0) ? floor(rola_ay) : ceil(rola_ay);
                    rola_ax -= _ix;
                    rola_ay -= _iy;
                    mover_para(x + _ix, y + _iy);
                }
                if (tempo >= ALTO_MIRAR) proxima_fase();
                break;
            case 3:   // a sombra trava
                z = ALTO_ALTURA;
                if (tempo >= ALTO_TRAVA) proxima_fase();
                break;
            case 4:   // cai
                esc_ax = 0.86; esc_ay = 1.18;
                z = ALTO_ALTURA * (1 - tempo / ALTO_CAIR);
                if (tempo >= ALTO_CAIR) {
                    z = 0;
                    tremer_tela(TREME_PULAO);
                    if (encosta_player(1.15)) machucar(DANO_PULAO);
                    ficar_tonta(ALTO_TONTA);
                    esc_x = 1.4; esc_y = 0.55; esc_vx = 0; esc_vy = 0;
                }
                break;
        }
        break;

    // ===== ROLAR: atravessa a sala ricocheteando nas paredes =====
    case "rolar":
        switch (fase) {
            case 0:   // aviso: gira no lugar, cada vez mais rápido
                lado = (_p.x < x) ? -1 : 1;
                giro += (tempo / ROLA_PREP) * 12;
                if (tempo >= ROLA_PREP) {
                    rola_dir = point_direction(x, y, _p.x, _p.y);
                    rola_ax = 0; rola_ay = 0;
                    batidas = 0;
                    proxima_fase();
                }
                break;
            case 1:   // rolando
                var _vel = rebatida ? REBATE_VEL : ROLA_VEL;
                // encostou em quem já começou o golpe forte: trava girando contra ele até o bico acertar
                var _travada = (!rebatida && encosta_player() && vai_rebater());
                if (_travada) _vel = 0;
                rola_ax += lengthdir_x(_vel, rola_dir);
                rola_ay += lengthdir_y(_vel, rola_dir);
                var _hx = lengthdir_x(1, rola_dir);
                var _hy = lengthdir_y(1, rola_dir);
                var _bateu = false;

                while (abs(rola_ax) >= 1) {
                    var _s = sign(rola_ax);
                    if (bate(x + _s, y)) { _hx = -_hx; rola_ax = 0; _bateu = true; break; }
                    x += _s;
                    rola_ax -= _s;
                }
                while (abs(rola_ay) >= 1) {
                    var _s = sign(rola_ay);
                    if (bate(x, y + _s)) { _hy = -_hy; rola_ay = 0; _bateu = true; break; }
                    y += _s;
                    rola_ay -= _s;
                }
                rola_dir = point_direction(0, 0, _hx, _hy);
                if (abs(_hx) > 0.1) lado = sign(_hx);
                giro += _travada ? 10 : 7 * _vel / ROLA_VEL;

                if (!rebatida && !_travada && encosta_player() && !vai_rebater()) machucar(DANO_ROLAR);
                if (_bateu && rebatida) {
                    // a bola rebatida se arrebenta na parede: abertura longa
                    tremer_tela(TREME_REBATE);
                    if (!ferir(DANO_REBATE)) exit;
                    ficar_tonta(REBATE_TONTA);
                    esc_x = 0.7; esc_y = 1.25; esc_vx = 0; esc_vy = 0;
                    hitstop = 5;
                }
                else if (_bateu) {
                    batidas++;
                    tremer_tela(TREME_RICOCHET);
                    if (batidas >= ROLA_BATIDAS) ficar_tonta(ROLA_TONTA);
                }
                else if (tempo > 600) ficar_tonta(ROLA_TONTA);   // segurança: nunca rola para sempre
                break;
        }
        break;

    // ===== TONTA: parada e vulnerável, a hora do golpe de barra cheia =====
    case "tonta":
        esc_ax = 1.06 + dsin(tempo * 8) * 0.03;
        esc_ay = 0.92 - dsin(tempo * 8) * 0.03;
        if (ultimo == "pulao" && !tonta_curta && tempo < 7) { esc_ax = 1.4; esc_ay = 0.55; }   // esborracha no chão antes de balançar
        if (tempo >= tonta_t) {
            if (tonta_curta) escolher_ataque();
            else mudar_estado("perseguir");
        }
        break;

    // ===== EMPURRADA: levou o golpe forte tonta, desliza para trás e volta a perseguir =====
    case "empurrada":
        esc_ax = 1.12; esc_ay = 0.88;
        rola_ax += lengthdir_x(emp_vel, rola_dir);
        rola_ay += lengthdir_y(emp_vel, rola_dir);
        var _ix = (rola_ax > 0) ? floor(rola_ax) : ceil(rola_ax);
        var _iy = (rola_ay > 0) ? floor(rola_ay) : ceil(rola_ay);
        rola_ax -= _ix;
        rola_ay -= _iy;
        mover_para(x + _ix, y + _iy);
        emp_vel *= 0.88;
        if (emp_vel < 0.3) mudar_estado("perseguir");
        break;
}

// mola: a escala corre para a do momento, passa um pouco e balança até parar
esc_vx = (esc_vx + (esc_ax - esc_x) * MOLA_FORCA) * MOLA_FREIO;
esc_vy = (esc_vy + (esc_ay - esc_y) * MOLA_FORCA) * MOLA_FREIO;
esc_x = clamp(esc_x + esc_vx, 0.6, 1.5);
esc_y = clamp(esc_y + esc_vy, 0.5, 1.5);

// a íris segue o tucano (tonta: fica girando)
var _ox, _oy;
if (estado == "tonta") { _ox = dcos(tempo * 9) * 7; _oy = dsin(tempo * 9) * 1.5; }
else {
    var _dir = point_direction(x, y - 31, _p.x, _p.y - 10);
    var _f   = min(1, point_distance(x, y - 31, _p.x, _p.y - 10) / 60);
    _ox = lengthdir_x(10 * _f, _dir);
    _oy = lengthdir_y(1.5 * _f, _dir);
}
olho_x = lerp(olho_x, _ox, 0.2);
olho_y = lerp(olho_y, _oy, 0.2);

// quem está com os pés mais embaixo na tela aparece na frente; no alto, ela passa por cima de tudo
if (z > 20) depth = _p.depth - 10;
else depth = _p.depth + ((_p.y >= y) ? 1 : -1);

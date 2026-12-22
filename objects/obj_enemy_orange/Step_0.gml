// hitstop
if (hitstop > 0) {
    hitstop--;
    if (!congelado) { speed_salva = image_speed; image_speed = 0; congelado = true; }
    exit;
}
else if (congelado) { image_speed = speed_salva; congelado = false; }

if (piscar > 0) piscar--;

if (levando_hit) {
    // pisca branco; no fim sai rolando
    hit_timer--;
    if (hit_timer <= 0) {
        if (morrer) { instance_destroy(); exit; }
        levando_hit = false;
        rolando     = true;
        batidas     = 0;
        rola_tempo  = 0;
        rola_vel    = 3;
        sprite_index = spr_rolar;
        image_index  = 0;
        image_speed  = 1;
        image_xscale = (lengthdir_x(1, rola_dir) < 0) ? -1 : 1;
    }
}
else if (empurrada) {
    // empurrão (golpe fraco): desliza para trás em passos inteiros, freando
    empurra_ax += lengthdir_x(empurra_vel, empurra_dir);
    empurra_ay += lengthdir_y(empurra_vel, empurra_dir);
    while (abs(empurra_ax) >= 1) {
        var _sx = sign(empurra_ax);
        empurra_ax -= _sx;
        if (!place_meeting(x + _sx, y, obj_wall)) x += _sx; else { empurra_ax = 0; break; }
    }
    while (abs(empurra_ay) >= 1) {
        var _sy = sign(empurra_ay);
        empurra_ay -= _sy;
        if (!place_meeting(x, y + _sy, obj_wall)) y += _sy; else { empurra_ay = 0; break; }
    }
    empurra_vel *= 0.8;
    if (empurra_vel < 0.2) {
        empurrada = false;
        image_speed = 1;
        if (hp <= 0) { instance_destroy(); exit; }   // o golpe fraco que zera a vida mata no fim do empurrão
        sprite_index = spr_idle;
        image_index = 0;
    }
}
else if (atordoado) {
    tonto_timer--;
    if (tonto_timer <= 0) {
        atordoado = false;
        sprite_index = spr_idle;
        image_index = 0;
    }
}
else if (rolando) {
    var hs = lengthdir_x(rola_vel, rola_dir);
    var vs = lengthdir_y(rola_vel, rola_dir);

    // bateu em outra fruta: as duas ficam tontas
    var outra = instance_place(x + hs, y + vs, obj_enemy_orange);
    if (outra != noone) {
        global.shake = 8;
        global.shake_forca = 2;
        hp -= 1;
        outra.hp -= 1;
        with (outra) atordoar();
        atordoar();
        exit;
    }

    var bateu = false;

    // paredes E arbustos (obj_bush é filho de obj_wall)
    if (place_meeting(x + hs, y, obj_wall)) {
        while (!place_meeting(x + sign(hs), y, obj_wall)) x += sign(hs);
        hs = -hs;
        bateu = true;
    }
    else x += hs;

    if (place_meeting(x, y + vs, obj_wall)) {
        while (!place_meeting(x, y + sign(vs), obj_wall)) y += sign(vs);
        vs = -vs;
        bateu = true;
    }
    else y += vs;

    rola_dir = point_direction(0, 0, hs, vs);
    image_xscale = (hs < 0) ? -1 : 1;
    image_speed = rola_vel / 1.3;

    if (bateu) batidas++;
    rola_tempo++;

    // rolando machuca o player (depois de uns quadros, pra não acertar quem acabou de bater)
    if (rola_tempo > 12 && place_meeting(x, y, obj_player)) {
        with (obj_player) tomar_dano(other.dano_rolando);
    }

    if (batidas >= 3 || rola_tempo >= 180) {
        rolando = false;
        image_speed = 1;
        image_xscale = 1;
        if (hp <= 0) { instance_destroy(); exit; }
        sprite_index = spr_idle;
        image_index = 0;
    }
}
else if (instance_exists(obj_player)) {
    var _p = obj_player;

    // anda sempre em pixels inteiros (depois de rolar a posição pode ter fração)
    if (frac(x) != 0 || frac(y) != 0) {
        var _rx = round(x);
        var _ry = round(y);
        if (!place_meeting(_rx, _ry, obj_wall)) { x = _rx; y = _ry; }
    }

    // se ficou dentro de uma parede, empurra pra fora
    if (place_meeting(x, y, obj_wall)) {
        for (var _r = 1; _r <= 8; _r++) {
            if      (!place_meeting(x + _r, y, obj_wall)) { x += _r; break; }
            else if (!place_meeting(x - _r, y, obj_wall)) { x -= _r; break; }
            else if (!place_meeting(x, y + _r, obj_wall)) { y += _r; break; }
            else if (!place_meeting(x, y - _r, obj_wall)) { y -= _r; break; }
        }
    }

    // 1) alvo: um ponto ao redor do player, num ângulo só dela (não se agrupam)
    var _dist = point_distance(x, y, _p.x, _p.y);
    var _ang  = point_direction(_p.x, _p.y, x, y);
    var _sep  = 70;   // separação desejada entre laranjas, em graus, vista do player
    var _desv = 0;
    var _eu   = id;
    with (obj_enemy_orange) {
        if (id != _eu && !rolando && !atordoado && !levando_hit && !empurrada) {
            var _d = angle_difference(_ang, point_direction(_p.x, _p.y, x, y));
            if (abs(_d) < _sep) {
                var _lado = (_d == 0) ? ((_eu < id) ? 1 : -1) : sign(_d);
                _desv += _lado * (_sep - abs(_d));
            }
        }
    }
    var _ang_alvo = _ang + clamp(_desv * 0.5, -90, 90);
    var _raio     = clamp(_dist * 0.75, 8, 64);   // longe: abre em leque; perto: fecha no player
    var _tx = _p.x + lengthdir_x(_raio, _ang_alvo);
    var _ty = _p.y + lengthdir_y(_raio, _ang_alvo);

    // se o ponto espalhado cair numa parede (ou não der pra ir reto até ele), usa o ponto do próprio lado
    if (global.grade_ia != -1
        && (mp_grid_get_cell(global.grade_ia, floor(_tx / 4), floor(_ty / 4)) == -1 || !ia_linha_livre(x, y, _tx, _ty))) {
        _tx = _p.x + lengthdir_x(8, _ang);
        _ty = _p.y + lengthdir_y(8, _ang);
    }

    // linha reta livre? vai direto; senão segue o caminho da grade ("puxando o fio")
    var _livre = (global.grade_ia == -1) || ia_linha_livre(x, y, _p.x, _p.y);
    if (!_livre) {
        caminho_timer--;
        if (caminho_timer <= 0) {
            caminho_timer = 15;
            var _ini = ia_celula_livre(x, y);
            var _fim = ia_celula_livre(_p.x, _p.y);
            caminho_ok = false;
            if (_ini != undefined && _fim != undefined) {
                caminho_ok = mp_grid_path(global.grade_ia, caminho, _ini[0], _ini[1], _fim[0], _fim[1], true);
            }
            caminho_i = 1;
        }
        if (caminho_ok) {
            var _n = path_get_number(caminho);
            if (_n > 0) {
                caminho_i = min(caminho_i, _n - 1);
                while (caminho_i + 1 < _n
                    && ia_linha_livre(x, y, path_get_point_x(caminho, caminho_i + 1), path_get_point_y(caminho, caminho_i + 1))) {
                    caminho_i++;
                }
                _tx = path_get_point_x(caminho, caminho_i);
                _ty = path_get_point_y(caminho, caminho_i);
            }
        }
    }
    else caminho_timer = 0;

    // 2) escolhe uma das 8 direções, com folga (não fica trocando no limite)
    var _falta = point_distance(x, y, _tx, _ty);
    if (dir_timer > 0) dir_timer--;

    if (dir8 != -1 && _falta < 3) dir8 = -1;   // chegou: para
    else if (_falta >= 6 || dir8 != -1) {      // parada, só volta a andar se o alvo se afastou
        var _a = point_direction(x, y, _tx, _ty);
        if (dir8 == -1) {
            dir8 = round(_a / 45) mod 8;
            dir_timer = 8;
        }
        else if (dir_timer <= 0 && abs(angle_difference(_a, dir8 * 45)) > 30) {
            dir8 = round(_a / 45) mod 8;
            dir_timer = 8;
        }
    }

    // 3) passos inteiros de 1 px
    var _andou = false;
    if (dir8 != -1) {
        var _mx = round(lengthdir_x(1, dir8 * 45));
        var _my = round(lengthdir_y(1, dir8 * 45));
        passo_acc += (_mx != 0 && _my != 0) ? anda_vel * 0.7071 : anda_vel;

        while (passo_acc >= 1) {
            passo_acc -= 1;
            if (pode_ir(x + _mx, y + _my)) { x += _mx; y += _my; _andou = true; }
            else {
                // bloqueada: tenta as duas direções vizinhas (45° para cada lado)
                var _desviou = false;
                for (var _s = -1; _s <= 1; _s += 2) {
                    var _d2 = (dir8 + _s + 8) mod 8;
                    var _ax = round(lengthdir_x(1, _d2 * 45));
                    var _ay = round(lengthdir_y(1, _d2 * 45));
                    if (pode_ir(x + _ax, y + _ay)) { x += _ax; y += _ay; _andou = true; _desviou = true; break; }
                }
                if (!_desviou) { passo_acc = 0; caminho_timer = 0; break; }   // espera e recalcula
            }
        }
    }
    else passo_acc = 0;

    // 4) sprite pela direção escolhida (não pela velocidade de cada quadro)
    if (_andou) parada_t = 0; else parada_t++;

    if (dir8 == -1 || parada_t > 12) {
        sprite_index = spr_idle;
        image_xscale = 1;
    }
    else {
        var _hx = round(lengthdir_x(1, dir8 * 45));
        var _hy = round(lengthdir_y(1, dir8 * 45));
        if (_hx != 0) {   // lados e diagonais usam o sprite de lado
            sprite_index = spr_andar_lado;
            image_xscale = (_hx < 0) ? 1 : -1;   // o sprite original olha pra esquerda
        } else {
            sprite_index = (_hy > 0) ? spr_andar_baixo : spr_andar_cima;
            image_xscale = 1;
        }
    }
    image_speed = 0.5;

    // encostou no player
    if (place_meeting(x, y, obj_player)) {
        with (obj_player) tomar_dano(other.dano_toque);
    }
}

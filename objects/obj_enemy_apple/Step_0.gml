if (piscar > 0) piscar--;
if (!instance_exists(obj_player)) exit;
var _p = obj_player;

vy_player = lerp(vy_player, _p.y - _p.yprevious, 0.15);

// de tempos em tempos escolhe um novo ponto perto da altura do player
novo_alvo_cd--;
if (novo_alvo_cd <= 0) {
    // sorteia até achar um ponto pelo menos passo_min longe de onde está
    var _novo = y;
    repeat (10) {
        _novo = round(clamp(_p.y + random_range(-desvio, desvio), 24, room_height - 8));
        if (abs(_novo - y) >= passo_min) break;
    }
    alvo_y = _novo;
    novo_alvo_cd = irandom_range(40, 110);
}

// vai até lá acelerando e freando, sempre em passos inteiros de 1 px
var _falta = alvo_y - y;
var _dir   = sign(_falta);

if (_dir != mov_dir) { vel = 0; passo_acc = 0; mov_dir = _dir; }   // virou ou chegou: recomeça do zero

if (_dir != 0) {
    var _vel_alvo = clamp(abs(_falta) * 0.08, 0.25, seg_vel);   // freia perto do ponto
    vel = lerp(vel, _vel_alvo, 0.1);
    passo_acc += vel;
    while (passo_acc >= 1) {
        passo_acc -= 1;
        if (!place_meeting(x, y + _dir, obj_wall)) {
            y += _dir;
            if (y == alvo_y) { passo_acc = 0; break; }   // chegou
        }
        else { vel = 0; passo_acc = 0; novo_alvo_cd = 0; break; }   // bateu: escolhe outro ponto
    }
}

// atira quando der vontade
tiro_cd--;
if (tiro_cd <= 0) {
    var _sx = x;
    var _sy = y - 9;
    var _alvo_x = _p.x;
    var _alvo_y = _p.y - 12;

    var _t = abs(_alvo_x - _sx) / tiro_vel;
    _alvo_y += vy_player * _t * random(previsao_max);  // às vezes prevê, às vezes não
    _alvo_y += random_range(-erro_y, erro_y);            // e erra um pouco
    _alvo_y = clamp(_alvo_y, 16, room_height - 16);

    var _s = instance_create_layer(_sx, _sy, layer, obj_enemy_apple_shot);
    _s.dir  = point_direction(_sx, _sy, _alvo_x, _alvo_y);
    _s.vel  = tiro_vel;
    _s.dono = id;

    tiro_cd = irandom_range(tiro_cd_min, tiro_cd_max);
}
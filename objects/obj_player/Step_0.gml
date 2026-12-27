if (invul > 0) invul--;

// hitstop: congela o player
if (hitstop > 0) {
    hitstop--;
    if (!congelado) { speed_salva = image_speed; image_speed = 0; congelado = true; }
    exit;
}
else if (congelado) { image_speed = speed_salva; congelado = false; }


//ENERGIA (fica antes do ataque, porque o ataque usa "exit")

var _dt_energia = min(delta_time / 1000000, 0.05);

// recarga sozinha depois do atraso
if (espera_recarga > 0) espera_recarga -= _dt_energia;
else energia = min(energia_max, energia + VEL_RECARGA * _dt_energia);

// barrinha: desce rápido até a energia de verdade e some um tempo depois do último ataque
if (barra_mostrada > energia) barra_mostrada = max(energia, barra_mostrada - energia_max / BARRA_ESVAZIA * _dt_energia);
else barra_mostrada = energia;
if (barra_tempo > 0) barra_tempo -= _dt_energia;

// acabou de encher: o tucano pisca branco
if (brilho > 0) brilho--;
if (energia < energia_max) barra_cheia = false;
else if (!barra_cheia) { barra_cheia = true; brilho = 10; }

// ---- só pra testar: apaga depois ----
if (keyboard_check_pressed(ord("1"))) tomar_dano();
if (keyboard_check_pressed(ord("2"))) tomar_dano(2);
if (keyboard_check_pressed(ord("3"))) curar();


//ATAQUE

// espaço começa o ataque (só se não estiver atacando)
if (!atacando && keyboard_check_pressed(vk_space)) {
    atacando = true;
    golpe_criado = false;
    golpe_forte  = (energia >= energia_max);   // barra cheia = golpe forte (antes de esvaziar!)
    atacar();   // esvazia a barra de energia

    switch (face) {
        case 2:  spr_ataque = spr_player_down_attack; break;
        case 3:  spr_ataque = spr_player_up_attack;   break;
        default: spr_ataque = spr_player_side_attack; break;
    }

    sprite_index = spr_ataque;
    image_index = 0;
    frame_anterior = 0;
    idle_ciclos = 0;
}

if (atacando) {
    // no quadro do golpe (o 2º, índice 1) cria a caixa na frente dele
    if (!golpe_criado && image_index >= 1) {
        golpe_criado = true;

        var hx = x, hy = y, hw = 20, hh = 18;
        switch (face) {
            case 3:  hx = x;                         hy = y - 30; hw = 28; hh = 16; break; // em cima da cabeça
            case 2:  hx = x;                         hy = y + 6;  hw = 28; hh = 14; break; // embaixo dos pés
            default: hx = x + ((lado == 1) ? 16 : -16); hy = y - 10;               break; // na frente
        }

        var hb = instance_create_layer(hx, hy, layer, obj_player_hit);
        hb.image_xscale = hw / sprite_get_width(spr_player_hit);
        hb.image_yscale = hh / sprite_get_height(spr_player_hit);
        hb.forte = golpe_forte;
    }

    // segurança: se a animação deu a volta e o Animation End não encerrou, encerra aqui
    if (image_index < frame_anterior) {
        atacando = false;
    }
        else {
        if (spr_ataque == spr_player_side_attack) image_xscale = (lado == 1) ? -1 : 1;
        else image_xscale = 1;

        // movimento lento durante o ataque (não muda a direção nem o sprite)
        var vel_ataque = 0.8;   // ~40% da velocidade normal: ajuste aqui
        var mx = (keyboard_check(vk_right) || keyboard_check(ord("D")))
               - (keyboard_check(vk_left)  || keyboard_check(ord("A")));
        var my = (keyboard_check(vk_down)  || keyboard_check(ord("S")))
               - (keyboard_check(vk_up)    || keyboard_check(ord("W")));

        if (mx != 0 || my != 0) {
            var d  = point_direction(0, 0, mx, my);   // diagonal não fica mais rápida
            var hs = lengthdir_x(vel_ataque, d);
            var vs = lengthdir_y(vel_ataque, d);

            mover(hs, vs);
        }

        frame_anterior = image_index;
        exit;
    }
}

// durante o ataque ele não anda nem troca de direção
if (atacando) {
    // segurança: se a animação deu a volta e o Animation End não encerrou, encerra aqui
    if (image_index < frame_anterior) {
        atacando = false;   // segue o Step normal, que volta para o idle
    }
    else {
        // só o ataque de lado espelha (pro último lado olhado); o de cima e o de baixo nunca
        if (spr_ataque == spr_player_side_attack) image_xscale = (lado == 1) ? -1 : 1;
        else image_xscale = 1;

        frame_anterior = image_index;
        exit;
    }
}


//MOVIMENTAÇÃO

var down = keyboard_check(ord("S"));
var up = keyboard_check(ord("W"));
var right = keyboard_check(ord("D"));
var left = keyboard_check(ord("A"));

var hor = right - left;
var ver = down - up;
var andando = (hor != 0 || ver != 0);

if (andando) {
    var dir = point_direction(0, 0, hor, ver);

    mover(lengthdir_x(vel, dir), lengthdir_y(vel, dir));
}


//CONTROLES DE DIREÇÃO PARA QUAL O JOGADOR ESTÁ OLHANDO

// a tecla pressionada por último define a direção
if (keyboard_check_pressed(ord("A"))) face = 0;
if (keyboard_check_pressed(ord("D"))) face = 1;
if (keyboard_check_pressed(ord("S"))) face = 2;
if (keyboard_check_pressed(ord("W"))) face = 3;

// soltou a tecla da direção atual: volta para outra segurada
var held = [left, right, down, up];
if (!held[face]) {
    if (up)         face = 3;
    else if (down)  face = 2;
    else if (right) face = 1;
    else if (left)  face = 0;
}

// guarda o último lado (esquerda/direita) para o ataque
if (face <= 1) lado = face;


//ANIMAÇÃO

// o image_index voltou para trás = a animação completou um ciclo
var terminou = (image_index < frame_anterior);

// os 3 sprites da direção atual
var spr_idle, spr_walk, spr_especial;

switch (face) {
    case 2:
        spr_idle     = spr_player_down_idle;
        spr_walk     = spr_player_down_walk;
        spr_especial = spr_player_down_look_sides;
        break;
    case 3:
        spr_idle     = spr_player_up_idle;
        spr_walk     = spr_player_up_walk;
        spr_especial = spr_player_up_look_sides;
        break;
    default: // 0 e 1 (lados)
        spr_idle     = spr_player_side_idle;
        spr_walk     = spr_player_side_walk;
        spr_especial = spr_player_lookdown;
        break;
}

var novo_sprite = andando ? spr_walk : spr_idle;

// não interrompe a animação especial enquanto ele continua parado
if (!andando && sprite_index == spr_especial) {
    novo_sprite = spr_especial;
}

if (sprite_index != novo_sprite) {
    // mudou de direção, começou ou parou de andar
    sprite_index = novo_sprite;
    image_index = 0;
    idle_ciclos = 0;
}
else if (terminou) {
    if (sprite_index == spr_idle) {
        idle_ciclos++;

        if (idle_ciclos >= 3) {      // 3 ciclos completos; a especial entra no lugar do 4º
            sprite_index = spr_especial;
            image_index = 0;
            idle_ciclos = 0;
        }
    }
    else if (sprite_index == spr_especial) {
        sprite_index = spr_idle;
        image_index = 0;             // recomeça a contagem
    }
}

frame_anterior = image_index;

// espelha só quando olha para a direita
image_xscale = (face == 1) ? -1 : 1;

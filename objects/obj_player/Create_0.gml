vel = 1.5;

face = 2; // 0 = esquerda, 1 = direita, 2 = baixo, 3 = cima
lado = 0; // último lado olhado: 0 = esquerda, 1 = direita (usado pelo ataque)
idle_ciclos = 0;
frame_anterior = 0;
atacando = false;

hitstop = 0;
congelado = false;
speed_salva = 1;

sprite_index = spr_player_down_idle;
spr_ataque = spr_player_side_attack; // sprite do ataque em andamento
image_index = 0;
image_speed = 1;
image_xscale = 1;

golpe_criado = false;   // já criou a caixa do golpe neste ataque?
golpe_forte  = false;   // este ataque saiu com a barra de energia cheia? (lança a laranja rolando)




hp_max  = 6;        // em meios corações: 6 = 3 corações
hp      = hp_max;

energia     = 100;
energia_max = 100;
ATRASO_RECARGA = 0.8;   // s sem recarregar depois do ataque
VEL_RECARGA    = 80;    // pontos/s
espera_recarga = 0;
barra_cheia = true;     // para perceber o momento em que ela enche
brilho      = 0;        // quadros piscando branco: "o golpe forte está pronto"

// barrinha de energia embaixo da sombra: escondida, só aparece quando ataca
BARRA_TEMPO   = 3;      // s visível depois do último ataque
BARRA_FADE    = 0.4;    // s do fade out
BARRA_ESVAZIA = 0.25;   // s para a barra cheia descer até o zero
barra_tempo    = 0;         // s que faltam para sumir (já contando o fade)
barra_mostrada = energia;   // o que ela desenha: desce aos poucos quando a energia zera

invul       = 0;
invul_tempo = 60;   // 1 s sem tomar dano de novo



/// cada hit tira meio coração
tomar_dano = function(_meios = 1) {
    if (invul > 0) return;
    hp = max(0, hp - _meios);
    invul = invul_tempo;
    // if (hp <= 0) { ... morte ... }
}



/// em meios corações: curar(2) devolve um inteiro
curar = function(_meios = 1) {
    hp = min(hp_max, hp + _meios);
}

/// chama isso toda vez que o player atacar
atacar = function() {
    energia = 0;                       // todo ataque esvazia a barra
    espera_recarga = ATRASO_RECARGA;   // e a recarga recomeça do zero
    barra_tempo = BARRA_TEMPO + BARRA_FADE;   // mostra a barrinha
    show_debug_message("ataque: energia = 0");   // aparece na janela Output; apaga depois
}

// ---- colisão com paredes ----
// caixa fixa nos pés: não muda com a animação, então ele não treme nem prende ao trocar de sprite
PES_W = 7;   // meia largura
PES_H = 6;   // altura, dos pés para cima

// parado em (_nx, _ny) os pés encostam numa parede? (obj_bush é filho de obj_wall)
bate_parede = function(_nx, _ny) {
    return collision_rectangle(_nx - PES_W, _ny - PES_H, _nx + PES_W, _ny - 1, obj_wall, false, true) != noone;
}

// anda um eixo de cada vez: na diagonal ele desliza pela parede em vez de parar
mover = function(_dx, _dy) {
    // se surgiu dentro de uma parede (troca de sala), sai pelo lado mais perto
    if (bate_parede(x, y)) {
        for (var _r = 1; _r <= 32; _r++) {
            if (!bate_parede(x + _r, y)) { x += _r; break; }
            if (!bate_parede(x - _r, y)) { x -= _r; break; }
            if (!bate_parede(x, y + _r)) { y += _r; break; }
            if (!bate_parede(x, y - _r)) { y -= _r; break; }
        }
    }

    var _passo = 0.25;   // encosta na parede sem deixar vão
    if (!bate_parede(x + _dx, y)) x += _dx;
    else repeat (ceil(abs(_dx) / _passo)) {
        if (bate_parede(x + sign(_dx) * _passo, y)) break;
        x += sign(_dx) * _passo;
    }

    if (!bate_parede(x, y + _dy)) y += _dy;
    else repeat (ceil(abs(_dy) / _passo)) {
        if (bate_parede(x, y + sign(_dy) * _passo)) break;
        y += sign(_dy) * _passo;
    }
}

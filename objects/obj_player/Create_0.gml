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




hp      = 100;
hp_max  = 100;

energia     = 100;
energia_max = 100;
ATRASO_RECARGA = 0.8;   // s sem recarregar depois do ataque
VEL_RECARGA    = 80;    // pontos/s
espera_recarga = 0;
barra_cheia = true;     // para perceber o momento em que ela enche
brilho      = 0;        // quadros piscando branco: "o golpe forte está pronto"
invul       = 0;
invul_tempo = 60;   // 1 s sem tomar dano de novo



tomar_dano = function(_d) {
    if (invul > 0) return;
    hp = max(0, hp - _d);
    invul = invul_tempo;
    // if (hp <= 0) { ... morte ... }
}



curar = function(_c) {
    hp = min(hp_max, hp + _c);
}

/// chama isso toda vez que o player atacar
atacar = function() {
    energia = 0;                       // todo ataque esvazia a barra
    espera_recarga = ATRASO_RECARGA;   // e a recarga recomeça do zero
    show_debug_message("ataque: energia = 0");   // aparece na janela Output; apaga depois
}
// gomo de laranja caído (x, y = centro do gomo)
sprite_index = spr_item_orange_segment;
image_speed  = 0;

// saída: voa numa direção aleatória por uma distância curta, freando
saindo     = true;
saida_dir  = random(360);
saida_dist = random_range(8, 40);         // distância sorteada, em px: umas caem perto, outras longe
saida_vel  = saida_dist * 0.12;           // velocidade inicial que percorre essa distância (par do 0.88 no Step)
saida_ax   = 0;                        // acumuladores (anda em pixels inteiros)
saida_ay   = 0;

// flutuação (só visual): sobe e desce devagar, cada gomo num ritmo
flut_t     = random(360);              // fase inicial diferente em cada gomo
flut_vel   = 3;                        // graus por quadro (~2 s por ciclo)
flut_amp   = 2;                        // px para cima e para baixo

// bate numa parede/arbusto? (caixa do gomo em volta do centro)
bate_parede = function(_nx, _ny) {
    return collision_rectangle(_nx - 5, _ny - 5, _nx + 5, _ny + 5, obj_wall, false, true) != noone;
};

// coleta: chegou perto, é sugado até o tucano e vai para o inventário
tipo        = "gomo_laranja";
RAIO_IMA    = 40;      // px: a partir daqui o tucano puxa o gomo
RAIO_COLETA = 5;       // px: chegou no corpo, foi pego
SUGA_ACEL   = 0.15;    // quanto a velocidade cresce por quadro (começa devagar)
SUGA_MAX    = 5;       // velocidade máxima, em px por quadro
sugando     = false;
suga_vel    = 0;
espera      = 0;       // quadros até poder ser pego (o drop do jogador usa ESPERA_DROP)
ESPERA_DROP = 60;      // 1 s

/// quanto dá para andar nessa direção sem bater em parede nem sair da sala (até _max)
espaco_livre = function(_dir, _max) {
    for (var _d = 2; _d <= _max; _d += 2) {
        var _nx = x + lengthdir_x(_d, _dir);
        var _ny = y + lengthdir_y(_d, _dir);
        if (_nx < 8 || _ny < 8 || _nx > room_width - 8 || _ny > room_height - 8 || bate_parede(_nx, _ny)) return _d - 2;
    }
    return _max;
};

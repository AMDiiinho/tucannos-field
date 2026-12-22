sprite_index = spr_enemy_apple;
hp = 3;

seg_vel   = random_range(0.8, 1.2);   // velocidade máxima (px por quadro)
desvio    = 64;                        // pode ir até 4 tiles acima ou abaixo do player
passo_min = 32;                        // cada troca anda pelo menos 2 tiles

// movimento em pixels inteiros (sem tremedeira)
y            = round(y);
alvo_y       = y;
novo_alvo_cd = irandom(60);   // começam fora de sincronia
vel          = 0;             // velocidade atual (acelera e freia)
mov_dir      = 0;             // -1 sobe, 1 desce, 0 parada
passo_acc    = 0;             // acumulador de passos (anda 1 px a cada 1.0)

tiro_cd_min = 70;    // atira em intervalos aleatórios entre ~1,2 s
tiro_cd_max = 150;   // e 2,5 s
tiro_cd = irandom_range(tiro_cd_min, tiro_cd_max);

tiro_vel     = 2.2;
previsao_max = 0.7;  // cada tiro sorteia uma previsão entre 0 e isso
erro_y       = 14;   // erro aleatório de altura no alvo, em px

vy_player = 0;
piscar    = 0;

levar_tiro = function(_dano) {
    hp -= _dano;
    piscar = 10;
    tiro_cd = irandom_range(tiro_cd_min, tiro_cd_max);
    global.shake = 4;
    global.shake_forca = 1;
    if (hp <= 0) instance_destroy();
};
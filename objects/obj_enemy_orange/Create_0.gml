hp = 3;
dist_min = 22;   // distância mínima entre laranjas (centro a centro)

// perseguir (movimento em pixels inteiros, 8 direções)
anda_vel  = 0.6;    // px por quadro (o player anda a 1.5)
dir8      = -1;     // direção atual (0 a 7, de 45 em 45°); -1 = parada
dir_timer = 0;      // quadros até poder reavaliar a direção
passo_acc = 0;      // acumulador de passos (anda 1 px a cada 1.0)
parada_t  = 0;      // quadros sem conseguir andar (para mostrar o idle)

caminho       = path_add();
caminho_ok    = false;
caminho_i     = 1;
caminho_timer = irandom(20);   // cada laranja recalcula num momento diferente

// dano no player
dano_toque   = 10;
dano_rolando = 15;

// levando golpe (piscada branca)
levando_hit = false;
hit_tempo   = 12;   // quadros piscando antes de sair rolando
hit_timer   = 0;
piscar      = 0;

// rolando
rolando    = false;
rola_dir   = 0;
rola_vel   = 3;
batidas    = 0;
rola_tempo = 0;

hitstop     = 0;
congelado   = false;
speed_salva = 1;

atordoado   = false;
tonto_tempo = 120;
tonto_timer = 0;
morrer      = false;

// pode dar um passo até (_nx, _ny)? (sem parede e sem se espremer contra outra laranja)
pode_ir = function(_nx, _ny) {
    if (place_meeting(_nx, _ny, obj_wall)) return false;
    var _ok = true;
    var _eu = id;
    with (obj_enemy_orange) {
        if (id != _eu) {
            var _d_novo = point_distance(_nx, _ny, x, y);
            if (_d_novo < other.dist_min && _d_novo < point_distance(other.x, other.y, x, y)) { _ok = false; break; }
        }
    }
    return _ok;
};

// empurrão (golpe fraco: barra de energia incompleta)
empurrada   = false;
empurra_dir = 0;
empurra_vel = 0;
empurra_ax  = 0;   // acumuladores (anda em pixels inteiros)
empurra_ay  = 0;

tomar_hit = function(_dano, _dir, _forte = true) {
    if (levando_hit) return;
    hp -= _dano;

    if (!_forte) {
        // golpe fraco: pisca e é empurrada um pouco (sem rolar)
        rolando     = false;
        atordoado   = false;
        empurrada   = true;
        empurra_dir = _dir;
        empurra_vel = 3;      // px no 1º quadro; vai diminuindo (~15 px no total)
        empurra_ax  = 0;
        empurra_ay  = 0;
        piscar      = 10;
        image_speed = 0;      // congela o quadro enquanto é empurrada
        dir8 = -1;
        passo_acc = 0;
        return;
    }

    // golpe forte: pisca e sai rolando
    if (rolando && hp <= 0) morrer = true;
    rolando     = false;
    atordoado   = false;
    empurrada   = false;
    levando_hit = true;
    hit_timer   = hit_tempo;
    piscar      = hit_tempo;
    rola_dir    = _dir;
    image_speed = 0;     // congela no quadro atual enquanto pisca
};

atordoar = function() {
    rolando     = false;
    levando_hit = false;
    empurrada   = false;
    image_speed = 1;
    image_xscale = 1;
    if (hp <= 0) { instance_destroy(); return; }
    atordoado   = true;
    tonto_timer = tonto_tempo;
    sprite_index = spr_tonto;
    image_index = 0;
};

spr_idle        = spr_enemy_orange_idle;
spr_rolar       = spr_enemy_orange_roll;
spr_tonto       = spr_enemy_orange_stun;
spr_andar_lado  = spr_enemy_orange_side_walk;
spr_andar_baixo = spr_enemy_orange_down_walk;
spr_andar_cima  = spr_enemy_up_walk;

sprite_index = spr_idle;
mask_index   = spr_enemy_orange_idle;
// MINI BOSS: laranja gigante de um olho só
if (flag("venceu_laranja_gigante")) { instance_destroy(); exit; }   // já foi derrotada: não volta

// ---------- ajustes ----------
hp_max = 150;            // alta para testar; para valer, uns 40
DANO_FRACO = 1;          // golpe do tucano com a barra incompleta
DANO_FORTE = 3;          // golpe com a barra cheia
DANO_FORTE_TONTA = 6;    // golpe com a barra cheia nela tonta (e encerra a tontura)
DANO_REBATE      = 8;    // rebatida, quando bate na parede

DERRUBA_TONTA = 45;      // golpe forte nos pulinhos: tontura curta
REBATE_VEL    = 5;       // velocidade da bola rebatida
REBATE_TONTA  = 150;     // tontura longa depois do rebate
EMPURRA_VEL   = 5;       // empurrão do golpe forte nela tonta

DANO_TOQUE  = 10;        // dano no tucano
DANO_ROLAR  = 15;
DANO_PULAO  = 20;

// perseguir (pulinhos)
PULO_DIST   = 44;        // px por pulinho
PULO_ALTURA = 16;
PULO_PREP   = 20;        // quadros agachada antes de pular
PULO_AR     = 26;        // quadros no ar
PULO_POUSO  = 16;        // quadros parada depois de cair
PULOS_MIN   = 3;         // pulinhos antes de um ataque especial
PULOS_MAX   = 5;

// pulão
ALTO_PREP   = 34;        // aviso: agacha e treme
ALTO_SUBIR  = 20;
ALTO_ALTURA = 260;       // sai da tela
ALTO_MIRAR  = 60;        // a sombra persegue o tucano
ALTO_MIRA_VEL = 2.2;     // velocidade da sombra (o tucano anda a 1.5)
ALTO_TRAVA  = 18;        // a sombra para: hora de sair de baixo
ALTO_CAIR   = 10;
ALTO_TONTA  = 80;        // abertura depois da queda

// rolar
ROLA_PREP    = 40;       // aviso: gira no lugar
ROLA_VEL     = 3.2;
ROLA_BATIDAS = 6;        // ricochetes até parar
ROLA_TONTA   = 120;      // abertura depois de rolar

// tremidas da tela: [quadros, força em px]
TREME_PULO     = [6, 1];
TREME_PULAO    = [28, 5];
TREME_RICOCHET = [12, 2];
TREME_REBATE   = [20, 4];

// distorção do corpo (mola): achata, estica e balança até voltar ao normal
MOLA_FORCA = 0.22;       // maior = reage mais rápido
MOLA_FREIO = 0.74;       // perto de 1 = balança mais tempo

// corpo no chão, a partir da origem (pés)
CORPO_W = 28;            // metade da largura
CORPO_H = 30;            // altura da base que bate nas paredes

// ---------- estado ----------
hp      = hp_max;
estado  = "";
fase    = 0;             // etapa dentro do estado
tempo   = 0;             // quadros desde que a etapa começou
pulos   = 0;             // pulinhos que faltam até o próximo especial
ultimo  = "";            // último ataque especial
repetiu = 0;

z        = 0;            // altura do chão
de_x = x; de_y = y;      // início e fim do pulinho
para_x = x; para_y = y;
rola_dir = 0;
rola_ax  = 0;            // acumuladores (anda em pixels inteiros)
rola_ay  = 0;
batidas  = 0;
giro     = 0;            // quanto já girou rolando, em graus (escolhe o quadro de spr_orange_boss_roll)
lado     = 1;            // 1 = rola para a direita, -1 = para a esquerda (espelha o sprite)
tonta_t  = 0;
tonta_curta = false;     // derrubada nos pulinhos (depois ataca em vez de voltar a pular)
rebatida = false;        // o tucano rebateu a bola
emp_vel  = 0;

piscar   = 0;            // piscada branca ao levar golpe
hitstop  = 0;
esc_x = 1; esc_y = 1;    // esticar e achatar
esc_ax = 1; esc_ay = 1;  // para onde a escala está indo
esc_vx = 0; esc_vy = 0;  // velocidade da mola
olho_x = 0; olho_y = 0;  // deslocamento da íris

x = round(x);
y = round(y);

// ---------- máquina de estados ----------
/// troca de estado: tudo recomeça da etapa 0
mudar_estado = function(_novo) {
    estado = _novo;
    fase   = 0;
    tempo  = 0;
    z      = 0;
    giro   = 0;
    rebatida = false;
    if (_novo == "perseguir") pulos = irandom_range(PULOS_MIN, PULOS_MAX);
};

/// próxima etapa do mesmo estado
proxima_fase = function() { fase++; tempo = 0; };

/// sorteia o ataque especial (nunca o mesmo três vezes seguidas)
escolher_ataque = function() {
    var _a = choose("pulao", "rolar");
    if (_a == ultimo) {
        repetiu++;
        if (repetiu >= 2) { _a = (_a == "pulao") ? "rolar" : "pulao"; repetiu = 0; }
    }
    else repetiu = 0;
    ultimo = _a;
    mudar_estado(_a);
};

/// fica parada e vulnerável por _t quadros
ficar_tonta = function(_t, _curta = false) {
    mudar_estado("tonta");
    tonta_t = _t;
    tonta_curta = _curta;
};

/// treme a tela: _t = [quadros, força]
tremer_tela = function(_t) { global.shake = _t[0]; global.shake_forca = _t[1]; };

// ---------- movimento ----------
encosta = function(_nx, _ny) {
    if (_nx - CORPO_W < 0 || _nx + CORPO_W > room_width || _ny - CORPO_H < 0 || _ny > room_height) return true;
    return collision_rectangle(_nx - CORPO_W, _ny - CORPO_H, _nx + CORPO_W, _ny - 1, obj_wall, false, true) != noone;
};
/// parede em (_nx, _ny)? (se já estiver dentro de uma, deixa sair)
bate = function(_nx, _ny) { return encosta(_nx, _ny) && !encosta(x, y); };

/// anda até o ponto de pixel em pixel, parando nas paredes
mover_para = function(_nx, _ny) {
    _nx = round(_nx);
    _ny = round(_ny);
    while (x != _nx) { var _s = sign(_nx - x); if (bate(x + _s, y)) break; x += _s; }
    while (y != _ny) { var _s = sign(_ny - y); if (bate(x, y + _s)) break; y += _s; }
};

/// o tucano está em cima da base dela? (_f aumenta a área)
encosta_player = function(_f = 1) {
    if (!instance_exists(obj_player)) return false;
    var _dx = (obj_player.x - x) / (32 * _f);
    var _dy = (obj_player.y - (y - 12)) / (20 * _f);
    return _dx * _dx + _dy * _dy <= 1;
};
/// o tucano já começou um golpe forte virado para ela? (quem vai rebater a bola não leva dano dela)
vai_rebater = function() {
    if (!obj_player.atacando || !obj_player.golpe_forte) return false;
    var _olhar = [180, 0, 270, 90];   // esquerda, direita, baixo, cima (igual ao "face" do tucano)
    var _dir   = point_direction(obj_player.x, obj_player.y - 10, x, y - 26);
    return abs(angle_difference(_olhar[obj_player.face], _dir)) <= 70;
};
machucar = function(_dano) { with (obj_player) tomar_dano(_dano); };

// ---------- levar golpe ----------
/// dá para acertar agora? (no alto, nunca; rolando, só com a barra cheia)
vulneravel = function(_forte) {
    if (z >= 20) return false;
    if (estado == "rolar" && fase == 1) return _forte && !rebatida;
    return true;
};

/// tira vida; devolve false se ela morreu
ferir = function(_d) {
    hp -= _d;
    piscar = 8;
    esc_x = 1.12;
    esc_y = 0.88;
    if (hp <= 0) { morrer(); return false; }
    return true;
};

/// golpe do tucano: o fraco só machuca, o forte muda o estado dela
tomar_hit = function(_forte, _dir) {
    if (!vulneravel(_forte)) return;
    if (!_forte) { ferir(DANO_FRACO); return; }

    if (estado == "rolar" && fase == 1) {
        // rebate a bola: ela sai voando na direção do golpe
        rebatida = true;
        rola_dir = _dir;
        rola_ax  = 0;
        rola_ay  = 0;
        tempo    = 0;
        piscar   = 8;
    }
    else if (estado == "tonta") {
        // fecha a abertura: dano alto e empurrão
        if (!ferir(DANO_FORTE_TONTA)) return;
        mudar_estado("empurrada");
        rola_dir = _dir;
        rola_ax  = 0;
        rola_ay  = 0;
        emp_vel  = EMPURRA_VEL;
    }
    else {
        if (!ferir(DANO_FORTE)) return;
        if (estado == "perseguir") ficar_tonta(DERRUBA_TONTA, true);   // derruba no meio dos pulinhos
    }
};

morrer = function() {
    global.flags[$ "venceu_laranja_gigante"] = true;
    global.shake = 20;
    global.shake_forca = 3;
    // usa a camada do tucano: ao mudar o depth, a laranja deixa de ter camada própria
    var _camada = instance_exists(obj_player) ? obj_player.layer : layer_get_id("Instances");
    repeat (8) instance_create_layer(x, y - 20, _camada, obj_item_orange_segment);
    instance_destroy();
};

mudar_estado("perseguir");

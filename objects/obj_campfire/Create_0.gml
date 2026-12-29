event_inherited();
// fogueira: começa apagada, só com brasa; o tucano chega perto, aperta E e ela acende de vez
// (x, y é o meio da base da lenha)

alcance_x = 24;
alcance_y = 22;
centro_dy = -5;
tecla_no_objeto = true;   // o aviso "E" aparece acima dela

// lembra que foi acesa, mesmo saindo e voltando para a sala
fogo_id = "acendeu_" + room_get_name(room) + "_" + string(xstart) + "_" + string(ystart);
acesa   = flag(fogo_id);
brilho  = 0;              // quadros piscando branco ao acender

// brasa: estes pixels do spr_campfire_off mudam de cor devagar, cada um no seu tempo
BRASA_CORES = [ #832929, #CA4141, #D74900, #F7722F, #FAC61E ];   // da mais fraca para a mais forte
BRASA_PASSO = 10;         // quadros parados em cada cor (maior = mais lento)
brasa_t  = irandom(999);
brasa_px = [[10, 3], [11, 3], [12, 3], [9, 4], [10, 4], [11, 4], [12, 4], [13, 4], [9, 5], [11, 5], [12, 5], [13, 5]];

// base sólida: ninguém passa por cima da lenha
var _p = instance_create_layer(x, y - 4, layer, obj_wall);
_p.image_xscale = 14 / 16;
_p.image_yscale = 8 / 16;

pode_interagir = function() { return !acesa; };
interagir = function() {
    acesa = true;
    global.flags[$ fogo_id] = true;
    brilho = 6;
    repeat (4) soltar_fumaca();   // sopro maior na hora de acender
};

if (acesa) sprite_index = spr_campfire_on;

// luz do fogo na lenha: 4 forças (spr_campfire_glow), seguindo a chama com um tremor por cima
LUZ_PASSO = 5;            // quadros parados em cada força (menor = treme mais rápido)
luz    = 1;
luz_cd = 0;

// fumaça: sopros que nascem no fogo, sobem com o vento, crescem e se desmancham
FUMACA_BRASA = 100;       // quadros entre um sopro e outro com a fogueira apagada (maior = menos fumaça)
FUMACA_CHAMA = 19;        // e com ela acesa
FUMACA_VENTO = 0.09;      // px por quadro para o lado (negativo = para a esquerda)
FUMACA_ALFA  = 0.45;      // de 0 a 1: o quanto ela tapa o que está atrás
// de onde ela sai, a partir da base da lenha: [para o lado, para cima]
FUMACA_PONTOS_CHAMA = [[-4, -21], [0, -25], [3, -22], [-2, -24], [4, -20]];
FUMACA_PONTOS_BRASA = [[-3, -10], [1, -12], [4, -9]];
fumaca_ponto = 0;
fumaca    = [];
fumaca_cd = 20;

soltar_fumaca = function() {
    var _pontos = acesa ? FUMACA_PONTOS_CHAMA : FUMACA_PONTOS_BRASA;
    var _n = array_length(_pontos);
    fumaca_ponto = (fumaca_ponto + irandom_range(1, _n - 1)) mod _n;   // nunca repete o ponto do sopro anterior
    var _de = _pontos[fumaca_ponto];
    array_push(fumaca, {
        x : x + _de[0] + random_range(-1, 1),
        y : y + _de[1] + random_range(-1, 1),
        vy : acesa ? random_range(0.34, 0.44) : random_range(0.2, 0.28),
        t : 0,
        vida : acesa ? irandom_range(95, 135) : irandom_range(70, 95),
        fase : random(360),
        maximo : acesa ? 5 : 1      // a da brasa é só um fiapo: não cresce
    });
};

passo_fumaca = function() {
    if (--fumaca_cd <= 0) {
        soltar_fumaca();
        fumaca_cd = round((acesa ? FUMACA_CHAMA : FUMACA_BRASA) * random_range(0.7, 1.3));
    }
    for (var _i = array_length(fumaca) - 1; _i >= 0; _i--) {
        var _f = fumaca[_i];
        _f.t++;
        _f.y -= _f.vy;
        _f.x += FUMACA_VENTO * (0.4 + _f.t / 60) + dsin(_f.fase + _f.t * 4) * 0.12;   // quanto mais alto, mais o vento leva
        if (_f.t >= _f.vida) array_delete(fumaca, _i, 1);
    }
};

repeat (140) passo_fumaca();   // ao entrar na sala a fumaça já está no ar

if (!instance_exists(obj_player)) exit;

var _dt = min(delta_time / 1000000, 0.05);   // segundos desde o último frame
var _hp = obj_player.hp;
var _en = obj_player.energia;

// ---------- vida ----------
// percebeu dano: reinicia a espera do rastro (golpes seguidos se acumulam)
if (_hp < vida_ultima) {
    var _dano = vida_ultima - _hp;
    espera_rastro = ATRASO_RASTRO;
    tremer     = 0.15 + _dano / 200;      // golpe maior treme mais tempo...
    tremer_amp = (_dano > 10) ? 2 : 1;    // ...e mais forte
    flash      = (_dano > 10) ? 0.09 : 0.05;
}
vida_ultima = _hp;

// a barra vermelha segue o valor: cai rápido, sobe devagar na cura
if (vida_mostrada > _hp) vida_mostrada = max(_hp, vida_mostrada - VEL_BATIDA * _dt);
if (vida_mostrada < _hp) vida_mostrada = min(_hp, vida_mostrada + VEL_CURA * _dt);

// o rastro espera e depois desce até a barra
if (espera_rastro > 0) espera_rastro -= _dt;
else if (vida_rastro > vida_mostrada) vida_rastro = max(vida_mostrada, vida_rastro - VEL_RASTRO * _dt);
if (vida_rastro < vida_mostrada) vida_rastro = vida_mostrada;   // nunca fica atrás

// ---------- energia ----------
var _en_max = obj_player.energia_max;
if (_en < en_ultima) {                               // atacou: a barra esvaziou
    espera_rastro_e = ATRASO_RASTRO_E;
}
if (_en >= _en_max && en_ultima < _en_max) {         // acabou de encher
    flash_e = PISCAR_CHEIA;                          // pisca branco
}
en_ultima = _en;

if (espera_rastro_e > 0) espera_rastro_e -= _dt;
else if (en_rastro > _en) en_rastro = max(_en, en_rastro - VEL_RASTRO_E * _dt);
if (en_rastro < _en) en_rastro = _en;   // recarregando: o rastro acompanha

// ---------- efeitos ----------
tremer  -= _dt;
flash   -= _dt;
flash_e -= _dt;
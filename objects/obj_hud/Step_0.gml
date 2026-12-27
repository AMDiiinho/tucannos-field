if (!instance_exists(obj_player)) exit;

var _dt = min(delta_time / 1000000, 0.05);   // segundos desde o último quadro
var _hp = obj_player.hp;

if (_hp < vida_ultima) {                     // levou um hit
    atingido = _hp div 2;
    tremer   = TREMER_HIT;
    flash    = FLASH_HIT;
}
vida_ultima = _hp;

tremer -= _dt;
flash  -= _dt;

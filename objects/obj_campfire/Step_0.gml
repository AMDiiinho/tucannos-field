event_inherited();   // aviso "E" e interação

if (acesa && sprite_index != spr_campfire_on) { sprite_index = spr_campfire_on; image_index = 0; }
if (brilho > 0) brilho--;
brasa_t++;
passo_fumaca();

// luz trêmula: mais forte quando o miolo da chama está alto
if (acesa && --luz_cd <= 0) {
    luz_cd = LUZ_PASSO + irandom_range(-1, 2);
    var _onda = 1.5 - 1.5 * dcos(360 * image_index / image_number);
    luz = clamp(round(_onda + random_range(-0.9, 0.9)), 0, 3);
}

// quem está com os pés mais embaixo na tela aparece na frente
if (instance_exists(obj_player)) depth = obj_player.depth + ((obj_player.y >= y) ? 1 : -1);

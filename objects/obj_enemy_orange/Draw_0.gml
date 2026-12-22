if (piscar > 0) gpu_set_fog(true, c_white, 0, 0);

// espelhado, o sprite de 25 px (origem 12) cai 1 px à esquerda: compensa
var _ox = (image_xscale < 0) ? 1 : 0;
draw_sprite_ext(sprite_index, image_index, floor(x) + _ox, floor(y),
                image_xscale, image_yscale, image_angle, image_blend, image_alpha);

if (piscar > 0) gpu_set_fog(false, c_white, 0, 0);

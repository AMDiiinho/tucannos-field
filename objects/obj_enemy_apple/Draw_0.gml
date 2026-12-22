if (piscar > 0) gpu_set_fog(true, c_white, 0, 0);
draw_sprite_ext(sprite_index, image_index, floor(x), floor(y),
                image_xscale, image_yscale, image_angle, image_blend, image_alpha);
if (piscar > 0) gpu_set_fog(false, c_white, 0, 0);
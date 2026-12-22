if (invul > 0 && (invul div 4) mod 2 == 0) exit;

draw_sprite_ext(sprite_index, image_index, floor(x), floor(y),
                image_xscale, image_yscale, image_angle, image_blend, image_alpha);
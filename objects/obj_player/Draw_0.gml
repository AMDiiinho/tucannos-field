// sombra nos pés (antes da piscada de dano, para ela não piscar junto)
var _sx = floor(x), _sy = floor(y) - 1;
draw_set_alpha(0.35);
draw_ellipse_color(_sx - 9, _sy - 3, _sx + 9, _sy + 3, c_black, c_black, false);
draw_set_alpha(1);

if (invul > 0 && (invul div 4) mod 2 == 0) exit;

if (brilho > 0) gpu_set_fog(true, c_white, 0, 0);
draw_sprite_ext(sprite_index, image_index, floor(x), floor(y),
                image_xscale, image_yscale, image_angle, image_blend, image_alpha);
if (brilho > 0) gpu_set_fog(false, c_white, 0, 0);

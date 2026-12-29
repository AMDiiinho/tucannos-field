// Só DESENHA os corações. A vida de verdade (hp) fica no obj_player.
// A energia é desenhada ao lado da cabeça do tucano, no Draw End do obj_player.

// ---------- ajustes (em pixels do jogo) ----------
hud_x = 6;               // canto de cima à esquerda do primeiro coração
hud_y = 6;
HUD_ESCALA   = 2;        // tamanho dos corações: use números inteiros, para os pixels não deformarem
CORACAO_DIST = 18;       // de um coração para o outro (antes de aumentar)
TREMER_HIT   = 0.2;      // s que os corações tremem ao levar um hit
FLASH_HIT    = 0.12;     // s que o coração atingido pisca branco

// 1 pixel da GUI = 1 pixel da arte (sem viewports, usa o tamanho da room)
var _cam = view_camera[0];
if (view_enabled && _cam != -1) display_set_gui_size(camera_get_view_width(_cam), camera_get_view_height(_cam));
else display_set_gui_size(room_width, room_height);

// ---------- estado ----------
vida_ultima = instance_exists(obj_player) ? obj_player.hp : 0;   // valor do quadro anterior, para perceber o dano
atingido = -1;   // qual coração perdeu a metade
tremer   = 0;    // segundos de tremida restantes
flash    = 0;    // segundos de piscar branco

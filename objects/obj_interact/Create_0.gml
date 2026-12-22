alcance_x = 14;       // distância pros lados
alcance_y = 12;       // distância pra cima/baixo
altura_tecla = 36;    // altura da tecla acima dos pés do player
centro_dx = 0;        // centro do objeto a partir da origem (sprites com origem no canto)
centro_dy = 0;
tecla_no_objeto = false;   // true = a tecla aparece acima do objeto, e não do player
perto = false;

pode_interagir = function() { return true; };
interagir      = function() { };
dano = 1;
forte = true;                    // o player troca: barra cheia = forte (rola), senão fraco (empurra)
duracao = 10;                    // frames em que o golpe fica ativo
atingidos = ds_list_create();    // inimigos que já levaram este golpe
visible = false;                 // true pra ver a caixa enquanto testa
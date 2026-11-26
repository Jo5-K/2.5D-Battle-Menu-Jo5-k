# 2.5D Battle Menu - Jo5-k — 0.1.0-beta.2

Primeiro protótipo funcional de paralaxe e profundidade baseado no **2D Battle Menu - Jo5-k**. Requer G1R **0.3.97+ / API 3**. É independente: inclui os menus, cenários, iluminação, detalhes, sombras, suporte a sprites e controles do mod 2D.

## Instalação e escolha de apresentação

Copie a pasta `battle_menu_25d_jo5k` do ZIP para `mods/`. Você pode manter **os dois mods carregados**. Se o 2D estiver instalado, atualize-o para **1.0.0-rc.4+**, que inclui a coordenação entre apresentações.

No gerenciador, habilite a opção **ENABLE 2.5D BATTLE** ou escolha **BATTLE PRESENTATION → 2.5D**. Durante a batalha, a primeira opção de **SELECT → Ajustes → Modo de batalha** alterna entre 2D, 2.5D e Original. O modo 2D só é selecionável quando seu mod está carregado. Escolher um modo desliga a apresentação do outro, sem desativar/descarregar os mods no gerenciador. Original mantém ambos sem substituir a batalha; para voltar, use as opções do gerenciador.

O primeiro carregamento deixa a apresentação 2.5D desligada até ser escolhida. A instalação local desta entrega foi configurada explicitamente para 2.5D. Preferências visuais não definidas são herdadas do 2D, sem sobrescrever escolhas próprias nem copiar o toggle de apresentação.

## Profundidade e câmera

- Câmera horizontal com oscilação contínua suave, ciclo de **20, 26,7 ou 40 segundos** e três amplitudes.
- Fundo em malha GPU de **50 vértices**, com deslocamentos diferentes ao longo da profundidade aparente. Sem processamento individual de pixels pela CPU.
- Pokémon, suas arenas e sombras usam o mesmo deslocamento do plano. Plano aliado mais próximo; inimigo mais distante; detalhes traseiros e primeiro plano usam fatores próprios.
- Fundo com margem de cobertura proporcional para evitar bordas vazias, preservando a proporção da imagem.
- Iluminação por horário, feixes, cavernas, detalhes e sprites ambientais do 2D preservados; sombras projetadas seguem a direção luminosa.
- HUD, ajustes e botões permanecem em coordenadas de tela; controles e regras de batalha seguem nativos.
- Paralaxe pode ser desligada separadamente; cena retorna à composição sem movimento. Ao terminar a batalha, o relógio de câmera é zerado. Malhas são liberadas ao sair.

Isso é **2.5D**, não modelos tridimensionais volumétricos: texturas e sprites continuam em pixel art, projetados em planos com deslocamentos distintos. O resultado conceitual é uma direção artística; esta beta usa os recursos existentes e não afirma reproduzir todos os volumes desenhados na arte conceitual.

## Testes e limites

Carregamento e alternância conjunta 2D/2.5D/Original, persistência das opções, reset da câmera e descarregamento testados nos cinco jogos pelo SDK oficial. Malhas e shaders compilados e renderizados com LÖVE 11.5 em GPU fora da tela: frames em 16:9, 4:3 e vertical, com posições de câmera diferentes. A composição das cenas de teste é simulada, **não captura de uma batalha real**. Não houve teste em Android ou validação de todas as animações/arenas em campanha.

Perspectiva e iluminação são aproximações. Mudanças bruscas de viewport, sprites de terceiros e efeitos de distorção incomuns ainda precisam de validação em jogo. Sem GPU/malha disponível, o fundo usa o desenho original e registra fallback. O mod 2D continua disponível separadamente.

## Créditos

Derivado de 2D Battle Menu - Jo5-k; preserva a proveniência e os avisos dos recursos KRS/Faendra e demais autores em `THIRD_PARTY_NOTICES.md`, `LICENSE.md` e `docs/credits/`. Não concede licença nova sobre Pokémon ou materiais de terceiros. Histórico do projeto em `docs/ORIGEM-2D.md`.

Referência do princípio de paralaxe: https://docs.godotengine.org/en/4.4/tutorials/2d/2d_parallax.html . A implementação usa LÖVE, não Godot.

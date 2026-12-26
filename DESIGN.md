# Direção (22/12/2026, segunda versão)
Calma. Referências dadas pelo Léo: Henrique e Juliano, Bruninho e Davi, Jorge e Mateus.
- Abertura só com a foto, sem texto. Logo pequena no centro, menu à esquerda, redes à direita.
- Fundo preto, um assunto por tela, muito respiro. Sofia Sans em tamanho médio.
- Texto só informa. Sem frase de efeito, sem letra gigante, sem aviso de som.
- Fotos das capas oficiais dele. O letreiro da música foi retirado da foto da abertura.

## Estrutura atual (22/12/2026, vale sobre o que estiver acima)
- Fonte única: Outfit, a mesma da logo. Fundo preto, painéis marrom #24140C, branco. Cantos arredondados grandes.
- Abertura: clipe em tela cheia que recolhe em cartão na rolagem. No celular entra Virando Freguês (1080p), porque o YouTube prende Saidinha em 480p ali.
- Celular: um player do YouTube por vez (desmonta/remonta em site.js) e um vigia que troca o quadro travado pela foto. Dois ou mais players derrubaram o navegador do aparelho real.
- Músicas: carrossel; a capa do centro define a cor da tela.
- Vídeos: cada um toca no próprio cartão.
- Agenda e contato: painéis marrons com foto.
- Biografia: fixa na tela, o texto acende com a leitura.
- Som: "Ouvir" toca a faixa completa do canal oficial no YouTube (5º campo de cada música em conteudo.js). Sem ela, entra o Spotify, que só libera uma prévia para quem não tem login.
- Clipe: a foto cobre o vídeo por 3,2 s a cada comando, tempo do ícone do YouTube. O resto da página só carrega depois que ele entra.
- Movimento: site.js põe `.sai` em cada parte e `.veio` quando ela aparece (vale em qualquer navegador). Só opacidade e transform. Fora da tela, `.dorme` pausa tudo. Cada parte tem a sua entrada: capas em leque, vídeos do lado, cartão da notícia virando com luz de palco, foto dos painéis andando devagar, ondas na capa que está tocando.
- Vidro líquido: classe `.vidro`. O CSS dá o vidro fosco e o contorno de luz; `vidro()` em site.js acrescenta o desvio da borda em navegadores Chromium. A placa nunca cobre o rosto dele.
- Qualidade do clipe: o iframe é montado maior e reduzido. 125% dá 1080p; 150% dá 1440p, só com 8 núcleos ou mais.

- Clipe rápido e nítido: o YouTube anuncia HD mas mostra uns 6 s em 360p; `onPlaybackQualityChange` em site.js recarrega nessa hora e o HD vem desde o primeiro quadro.
- No celular o clipe entra enquadrado de lado (classe `pano`) e desliza ao centro depois de 3,4 s, porque o YouTube desenha um botão no centro ao começar. Trecho inicial: `inicioDoClipe` em index.html.
- Imagens fora da abertura esperam o clipe entrar (`fila`). Ao mudar css ou js, aumentar o `?v=` em index.html.

- Abertura com arquivo próprio (`public/midia`): Saidinha de 1:38 a 1:54 (cenas mais nítidas): corte vertical Full HD para celular, versão leve para internet fraca e o original sem recomprimir para computador. A foto de abertura é o primeiro quadro do vídeo. Ordem: GitHub, pasta midia, YouTube (`MIDIA`, `temFita` e `montaClipe` em index.html).
- O som do clipe é a música inteira, começando no mesmo ponto do vídeo (`TRECHO` em site.js). Músicas com arquivo próprio ficam em `SOM`; as outras tocam pelo YouTube.

- Destaque (`#destaque`): Leo, da dupla com Victor, no palco com Johnatan (Banda B, 21/12/2026). Texto fixo em index.html.
- Instagram: a foto com link (`.fachada`) aparece na hora. As publicações entram por cima só quando o Instagram avisa que abriu (mensagem MEASURE). Se ele não responder, fica a foto com o link, nunca um quadro vazio.
- Velocidade: tudo que é pesado (players, Instagram) passa por `quieto()`, que espera a rolagem parar. `mede()` percebe aparelho lento e liga a classe `leve`, sem desfoque sobre o vídeo. No celular, as fotos usam os cortes `-m.webp`.

- Celular: Instagram NUNCA embutido (no Brave do Léo, Android, o quadro caiu por falta de memória, 23/12/2026). Só a foto com link, que abre o aplicativo. No computador ele entra por cima da foto.

- Noite com o Leo (`#noite`): `midia/leo-1..3.mp4` (originais do Instagram, sem recomprimir) num único `<video>`; capas em `fotos/leo-N.webp`. Mudo ao aparecer, som no toque, emenda o próximo. Qualquer outro som do site o pausa via `leo.para()` em `fechaVideo()`.

- Logo: arte enviada pelo Léo em 24/12/2026, redesenhada em vetor. `public/logo.svg` (completa, letras brancas), `public/icone.svg` (emblema), símbolos `#jl` e `#jl-nome` no index. Cores do emblema: #1C1213, #5D1E27, #712D38. Ícones de aplicativo sobre #D7DBDE.
- Som do clipe: entra no primeiro clique, toque ou tecla (regra dos navegadores). Desligar vale só para a visita. Voltar ao topo religa, se nada mais toca e a pessoa não desligou.

- Instagram: grade 3x2 (`.grade`, `fotos/ig-1..6.webp`, 560x700), um link só para o perfil. No celular fica só ela, com Seguir ao lado do @. No computador as publicações entram por cima quando carregam. Não usar quadro borrado do clipe em tamanho grande.

## Televisão e navegador antigo
- O começo do index testa o navegador. TV (pelo nome) ou navegador sem recursos de 2021 recebe `estilo-antigo.css` e as classes `antigo leve` (e `telao` nas TVs reconhecidas). Os outros usam `estilo.css`.
- `estilo-antigo.css`: só flex, posição absoluta e medidas em vw. Proibido grid, gap, var(), clamp/min/max, inset, aspect-ratio, translate/scale soltos. **Toda mudança de visual em estilo.css precisa ser repetida lá.**
- `antigo.js` completa funções que faltam. Letras em `outfit-350/500.woff`, sem a marca de sobreposição, que o Chrome antigo recusa.
- TV toca uma mídia por vez: abertura usa `midia/saidinha-tv.mp4`, com o som no próprio vídeo. Prévia do Leo e Instagram embutido ficam desligados.
- Conferido em Chrome 56, 61 e 69 e em TV Samsung simulada.
- Identificador (`APARELHO` no começo do index): tipo (tv, celular, tablet, computador), como reconheceu, o que falta no navegador. Classe `ap-<tipo>` no html. `?tv`, `?celular`, `?computador` forçam. `confere()` em site.js mede a página pronta e troca para o estilo compatível se o topo não bater.
- Controle remoto: com `TV`, as setas levam ao botão mais próximo; contorno de foco só com a classe `controle`.

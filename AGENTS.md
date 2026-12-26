# Site oficial do cantor Johnatan Luccas

Você está ajudando o Johnatan, dono do site. Ele não é programador. Responda sempre em português do Brasil, simples e curto, um passo de cada vez.

## Situação
- Site no ar: https://johnatanluccas.com.br (Firebase Hosting, projeto `jluccas`, plano gratuito Spark).
- Painel: https://jluccas.web.app/painel/ . O login é o Google dele. Ali ele muda agenda, músicas, clipes, WhatsApp e história **sem mexer no código**.
- Domínio: registrado no nome dele, no KingHost, renovação anual. DNS: A `@` 199.36.158.100, TXT `@` hosting-site=jluccas, CNAME `www` jluccas.web.app.
- Publicação: tudo que entra na `main` é conferido e vai ao ar sozinho em poucos minutos (`.github/workflows/publicar.yml`).

## Antes de mudar qualquer coisa
1. Veja se o painel já resolve. Data de show, música, clipe, telefone e biografia se mudam no painel, não aqui.
2. Explique em uma ou duas frases o que vai fazer.
3. Trabalhe em um ramo novo e abra um pull request. **Nunca envie direto para a `main`**: é o Johnatan quem aprova, no botão "Merge pull request".
4. Rode `python3 confere.py` antes de abrir o pull request. Ele precisa terminar com "Tudo certo com o site."
5. No pull request, escreva em português o que muda para quem visita o site. Diga o que você testou e o que não conseguiu testar.
6. Depois da aprovação, lembre o Johnatan de abrir o site no celular e olhar. Para desfazer: abrir o pull request aprovado e tocar em "Revert".

## Arquivos
- `public/index.html`, `estilo.css`, `site.js`: o site. `public/conteudo.js`: textos e listas padrão, usados quando o painel não tem nada publicado.
- `public/painel/index.html`: o painel. `public/midia/`: vídeos e áudio. `public/fotos/`: fotos.
- `public/estilo-antigo.css` e `antigo.js`: versão para TV e navegador antigo. **Mudança visual em `estilo.css` precisa ser repetida em `estilo-antigo.css`**, sem grid, gap, clamp, var, inset nem aspect-ratio.
- `DESIGN.md`: decisões de visual e de som. Leia antes de mexer no visual ou no player.
- `prepara.py`: gera versão, endereço dos vídeos e a trava de segurança. Roda sozinho na publicação; não envie o `firebase.json` que ele cria.

Ver o site no computador: `cd public && python3 -m http.server 8137` e abrir http://localhost:8137 .

## Gosto do Johnatan
Padrão de artista nacional, moderno, com movimento. Preto, marrom e branco. Evite frases de efeito, texto gigante, aviso de "com som / sem som", poluição visual e cara de modelo pronto.

## Regras que não podem ser quebradas
- Site sem etapa de build e sem framework. Não adicione dependências sem necessidade real.
- Só um som por vez. Teste isso em toda mudança de `site.js`.
- Texto vindo do banco entra com `textContent`, nunca `innerHTML`.
- Serviço externo novo (outro player, fonte, estatística) precisa entrar na trava de segurança, em `prepara.py`, senão o navegador bloqueia.
- Foto em JPG ou WebP, até 300 KB. Vídeo em MP4 H.264, com `+faststart`. Nenhum arquivo acima de 95 MB.
- Vídeos vêm primeiro do GitHub Pages deste repositório (`window.MIDIA`), porque o plano gratuito do Firebase entrega 360 MB por dia. Não mude isso para o Firebase. O repositório precisa continuar público e com o Pages ligado.
- Não use música, foto ou vídeo de outra pessoa sem autorização.

## Segurança
- Nunca peça senha, código de verificação ou chave ao Johnatan, nem escreva isso em arquivo: este repositório é público.
- A chave de publicação fica em Settings, Secrets and variables, Actions, com o nome `FIREBASE_SERVICE_ACCOUNT`. Só permite publicar o site.
- Não mude para o plano Blaze, não cadastre cartão, não apague projeto, banco, domínio ou repositório sem explicar o que se perde e ele confirmar.
- `modelo.rules` são as permissões do banco: só o e-mail do dono grava. Não afrouxe.

## Pendências conhecidas
- Cinco músicas ainda tocam pelo YouTube com o vídeo escondido, e as regras do YouTube pedem o player visível. O certo é pôr o MP3 delas em `public/midia/` e ligar em `SOM`, no `site.js`.
- Confirmar o WhatsApp do contato e testar em iPhone de verdade.

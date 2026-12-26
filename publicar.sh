#!/usr/bin/env bash
# Publica o site na conta Google do dono. Uso: ./publicar.sh   |   ./publicar.sh sair
set -uo pipefail
cd "$(dirname "$0")"
export XDG_CONFIG_HOME="$PWD/.conta"   # login separado: não mexe na conta Firebase deste computador
mkdir -p .conta; chmod 700 .conta
FB=("$PWD/.ferramenta/node_modules/.bin/firebase")
if ! "${FB[@]}" --version >/dev/null 2>&1; then
  echo "Preparando a ferramenta de publicação. Só na primeira vez, leva alguns minutos."
  npm install --prefix .ferramenta firebase-tools@16.0.1 --no-fund --no-audit --loglevel=error || { echo "Não baixou. Confira a internet e rode de novo."; exit 1; }
fi
abrir(){ echo "Página: $1"; xdg-open "$1" >/dev/null 2>&1 || true; }
# sem tela própria (terminal do Firebase no navegador), o login é por link e código
LINK=(); [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ] && [ -z "${CLOUD_SHELL:-}" ] || LINK=(--no-localhost)
if [ "${1:-}" = sair ]; then "${FB[@]}" logout; rm -rf .conta; echo "A conta dele saiu deste computador."; exit; fi
email(){ "${FB[@]}" login:list --json 2>/dev/null | python3 -c 'import sys,json
try: print(json.load(sys.stdin)["result"][0]["user"]["email"])
except Exception: pass'; }

echo; echo "PASSO 1 de 4: conta do dono"
DONO=$(email)
if [ -z "$DONO" ]; then
  echo "Quem entra é o JOHNATAN, com o Google DELE."
  [ ${#LINK[@]} -gt 0 ] && echo "Abra o link que aparecer, entre, copie o código e cole aqui. Se perguntar algo em inglês, responda n e Enter."
  "${FB[@]}" login ${LINK[@]+"${LINK[@]}"} || { echo "O login não foi concluído. Rode ./publicar.sh de novo."; exit 1; }
  DONO=$(email)
fi
[ -n "$DONO" ] || { echo "Não consegui ler a conta. Rode ./publicar.sh de novo."; exit 1; }
read -rp "O site vai ficar na conta $DONO. Está certo? (s/n) " R
[[ "$R" =~ ^[sS] ]] || { "${FB[@]}" logout; echo "Saí dessa conta. Rode de novo e entre com a certa."; exit 1; }

echo; echo "PASSO 2 de 4: projeto gratuito"
if [ -s .projeto ]; then P=$(cat .projeto); else
  # aproveita o projeto que ele já criou no site do Firebase
  P=$("${FB[@]}" projects:list --json 2>/dev/null | python3 -c 'import sys,json
try: print(next((p["projectId"] for p in json.load(sys.stdin)["result"] if "johnatan" in (p["projectId"]+p.get("displayName","")).lower()),""))
except Exception: pass')
  [ -n "$P" ] || for ID in johnatan-luccas johnatanluccas johnatan-luccas-oficial "johnatan-luccas-$RANDOM"; do
    if "${FB[@]}" projects:create "$ID" -n "Johnatan Luccas" > .saida 2>&1; then P=$ID; break; fi
    grep -qiE "already|exists|in use" .saida || break
  done
  if [ -z "$P" ]; then
    echo "Na primeira vez, o Google pede que o dono aceite os termos do Firebase."
    echo "Vou abrir a página. Ele cria um projeto com o nome Johnatan Luccas e aceita os termos."
    abrir "https://console.firebase.google.com/"
    read -rp "Depois, copie o ID do projeto e cole aqui: " P
  fi
  "${FB[@]}" apps:list --project "$P" >/dev/null 2>&1 || { echo "Não achei o projeto $P nessa conta. Rode ./publicar.sh de novo."; exit 1; }
  echo "$P" > .projeto
fi
echo "Projeto: $P"

echo; echo "PASSO 3 de 4: painel e segurança"
DONO=$(printf %s "$DONO" | tr 'A-Z' 'a-z')
[[ "$DONO" =~ ^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]+$ ]] || { echo "O e-mail da conta veio estranho: $DONO. Parei por segurança."; exit 1; }
sed "s/EMAIL_DO_DONO/$DONO/" modelo.rules > firestore.rules
python3 confere.py || { echo "O site tem algo quebrado, então parei antes de publicar."; exit 1; }
python3 prepara.py "$P" "$DONO" || exit 1
"${FB[@]}" apps:list WEB --project "$P" --json 2>/dev/null | grep -q '"appId"' || "${FB[@]}" apps:create WEB "Site" --project "$P" || exit 1
"${FB[@]}" firestore:databases:list --project "$P" 2>/dev/null | grep -q "(default)" || \
  "${FB[@]}" firestore:databases:create "(default)" --location southamerica-east1 --project "$P" || {
    echo "Crie o banco nesta página, no botão Criar banco de dados, e volte aqui."
    abrir "https://console.firebase.google.com/project/$P/firestore"; read -rp "Pronto? Aperte Enter. "; }
"${FB[@]}" deploy --only firestore:rules --project "$P" || { echo "As permissões não subiram, então parei antes de publicar. Rode ./publicar.sh de novo."; exit 1; }
"${FB[@]}" deploy --only auth --project "$P" || {
    echo "Ligue o login do Google nesta página: Google, Ativar, Salvar. Depois volte aqui."
    abrir "https://console.firebase.google.com/project/$P/authentication/providers"; read -rp "Pronto? Aperte Enter. "; }

echo; echo "PASSO 4 de 4: publicação"
"${FB[@]}" deploy --only hosting --project "$P" || { echo "O site não subiu. Rode ./publicar.sh de novo."; exit 1; }
U="https://$P.web.app"
curl -sf "$U/" | grep -q "Johnatan Luccas" && curl -sf "$U/__/firebase/init.json" | grep -q "$P" && echo && echo "NO AR: $U" && echo "PAINEL: $U/painel/ (conta $DONO)" && abrir "$U" \
  || echo "O site subiu, mas ainda não respondeu. Espere um minuto e abra $U"
echo "Falta ligar o johnatanluccas.com.br: volte ao ./assistente.sh e escolha a opção 2."

#!/usr/bin/env bash
# Coloca o site no GitHub do dono e liga ao Firebase dele. Rodar no Cloud Shell, com a conta Google do dono:
# bash <(curl -fsSL https://raw.githubusercontent.com/leonardorlf/site-johnatan-luccas/main/ligar.sh)
set -uo pipefail
P=${PROJETO:-jluccas}; MODELO=leonardorlf/site-johnatan-luccas; NOME=site-johnatan-luccas; CONTA="github-site@$P.iam.gserviceaccount.com"
T=$(mktemp -d); chmod 700 "$T"; trap 'rm -rf "$T"' EXIT
para(){ echo; echo "PAREI: $1"; echo "Pode rodar o mesmo comando de novo, sem medo. Se repetir, copie esta tela para a sua IA ou para o Léo."; exit 1; }
tenta(){ local i; for i in 1 2 3 4 5 6; do "$@" >"$T/saida" 2>&1 && return 0; sleep "${ESPERA:-6}"; done; tail -3 "$T/saida"; return 1; }

echo; echo "PASSO 1 de 5: conferindo a sua conta Google"
command -v gcloud >/dev/null || para "este comando precisa ser colado no Cloud Shell do Google, não no terminal do computador."
gcloud projects describe "$P" >"$T/saida" 2>&1 || para "a conta do Cloud Shell não tem acesso ao projeto $P. Entre com o Gmail que você usou no Firebase e, se aparecer uma janela, toque em Autorizar."
echo "Certo: projeto $P."

echo; echo "PASSO 2 de 5: entrar no seu GitHub"
if ! command -v gh >/dev/null; then
  V=2.62.0; curl -fsSL "https://github.com/cli/cli/releases/download/v$V/gh_${V}_linux_amd64.tar.gz" | tar xz -C "$T" && PATH="$T/gh_${V}_linux_amd64/bin:$PATH" || para "não consegui baixar o programa do GitHub."
fi
if ! gh auth status >/dev/null 2>&1; then
  echo "Vai aparecer um código de 8 letras e números. Copie o código, aperte Enter,"
  echo "abra https://github.com/login/device, cole o código e toque em Authorize."
  gh auth login --hostname github.com --git-protocol https --web --scopes repo,workflow || para "o login no GitHub não terminou."
fi
EU=$(gh api user -q .login) || para "não consegui ler o seu usuário do GitHub."
read -rp "Este é o SEU usuário do GitHub: $EU. Está certo? (s/n) " R
[[ "$R" =~ ^[sS] ]] || { gh auth logout --hostname github.com >/dev/null 2>&1; para "saí dessa conta. Rode de novo e entre com a sua."; }

echo; echo "PASSO 3 de 5: copiando o site para o seu GitHub"
if gh repo view "$EU/$NOME" >/dev/null 2>&1; then echo "Já estava lá."; else
  gh repo create "$NOME" --public --template "$MODELO" --description "Site oficial do cantor Johnatan Luccas" || para "não consegui criar a cópia do site."
fi
tenta gh api "repos/$EU/$NOME/contents/.firebaserc" || para "a cópia ainda não ficou pronta. Espere um minuto."
# os vídeos saem daqui, para não gastar o limite gratuito do Firebase
gh api "repos/$EU/$NOME/pages" >/dev/null 2>&1 || tenta gh api -X POST "repos/$EU/$NOME/pages" -f "source[branch]=main" -f "source[path]=/" || echo "Aviso: não liguei o GitHub Pages. O site funciona, e os vídeos continuam vindo do endereço do Léo."

echo; echo "PASSO 4 de 5: ligando o GitHub ao Firebase"
if gh secret list -R "$EU/$NOME" 2>/dev/null | grep -q FIREBASE_SERVICE_ACCOUNT && [ -z "${NOVA_CHAVE:-}" ]; then echo "Já estava ligado."; else
  gcloud services enable iam.googleapis.com cloudresourcemanager.googleapis.com --project "$P" >"$T/saida" 2>&1 || { tail -3 "$T/saida"; para "o Google não liberou o serviço de permissões."; }
  gcloud iam service-accounts describe "$CONTA" --project "$P" >/dev/null 2>&1 || gcloud iam service-accounts create github-site --display-name "Publicar o site pelo GitHub" --project "$P" >"$T/saida" 2>&1 || { tail -3 "$T/saida"; para "não consegui criar a permissão de publicar."; }
  # só o necessário para publicar: não enxerga nem muda o banco, o domínio ou a conta
  for F in roles/firebasehosting.admin roles/serviceusage.apiKeysViewer; do
    tenta gcloud projects add-iam-policy-binding "$P" --member "serviceAccount:$CONTA" --role "$F" --condition None --quiet || para "não consegui dar a permissão $F."
  done
  tenta gcloud iam service-accounts keys create "$T/chave.json" --iam-account "$CONTA" --project "$P" || para "o Google não deixou criar a chave."
  gh secret set FIREBASE_SERVICE_ACCOUNT -R "$EU/$NOME" < "$T/chave.json" || para "não consegui guardar a chave no GitHub."
  rm -f "$T/chave.json"; echo "Ligado. A chave ficou guardada em segredo no seu GitHub."
fi

echo; echo "PASSO 5 de 5: publicando pela primeira vez. Leva alguns minutos."
B="https://$(printf %s "$EU" | tr 'A-Z' 'a-z').github.io/$NOME/public/midia/saidinha-celular.mp4"
for i in $(seq "${VOLTAS:-40}"); do curl -sfI "$B" >/dev/null && break; sleep "${ESPERA:-8}"; done
tenta gh workflow run publicar.yml -R "$EU/$NOME" || para "não consegui iniciar a publicação."
sleep "${ESPERA:-8}"; ID=$(gh run list -R "$EU/$NOME" --workflow publicar.yml --event workflow_dispatch --limit 1 --json databaseId -q '.[0].databaseId')
if gh run watch "$ID" -R "$EU/$NOME" --exit-status >/dev/null 2>&1; then
  echo; echo "PRONTO! O site é seu, do código ao endereço."
  echo "Seu GitHub do site: https://github.com/$EU/$NOME"
  echo "Site no ar:         https://johnatanluccas.com.br"
  echo "Agora ligue a sua IA (passo 3 do guia)."
else
  para "a publicação deu erro. Veja o motivo em https://github.com/$EU/$NOME/actions. O site que está no ar continua funcionando."
fi

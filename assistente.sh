#!/usr/bin/env bash
# Tudo da entrega em um lugar só. Uso: ./assistente.sh
cd "$(dirname "$0")"
export XDG_CONFIG_HOME="$PWD/.conta"
abrir(){ xdg-open "$1" >/dev/null 2>&1 || true; }
precisa(){ [ -s .projeto ] && [ -d .conta ] && [ -d .ferramenta/node_modules ] || { echo; echo "Primeiro publique o site, na opção 1."; return 1; }; }
limpa(){ printf %s "$1" | tr 'A-Z' 'a-z' | sed -E 's#^ *https?://##; s#^www\.##; s#[/ ].*$##'; }
vale(){ [[ "$1" =~ ^([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z]{2,}$ ]]; }
while :; do
  echo; echo "=== SITE DO JOHNATAN LUCCAS ==="
  [ -s .projeto ] && echo "No endereço: https://$(cat .projeto).web.app"
  [ -s .dominio ] && echo "Domínio:     https://$(cat .dominio)"
  echo; echo "1  Publicar o site (ou atualizar)"; echo "2  Ligar o domínio comprado"; echo "3  Conferir se o domínio já funciona"
  echo "4  Ver o site neste computador"; echo "5  Tirar a conta dele deste computador"; echo "0  Sair"; echo
  read -rp "Digite o número e aperte Enter: " O || exit 0
  case "$O" in
    1) ./publicar.sh;;
    2) precisa || continue
       echo; read -rp "Aperte Enter para usar johnatanluccas.com.br, ou digite outro domínio: " D; D=$(limpa "${D:-johnatanluccas.com.br}"); vale "$D" || { echo "Não parece um domínio. Escreva só o endereço, sem https."; continue; }
       echo "Ligando $D ao site. Leva até um minuto."
       if node dominio.js "$(cat .projeto)" "$D"; then echo "$D" > .dominio
         echo; echo "Onde colar no KingHost: entre no painel, toque no domínio e em Gerenciar DNS."
         echo "Deixe esta janela aberta e copie os códigos. Depois use a opção 3 para conferir."
       fi;;
    3) precisa || continue; [ -s .dominio ] || { echo "Nenhum domínio ligado ainda. Use a opção 2."; continue; }
       node dominio.js "$(cat .projeto)" "$(cat .dominio)" conferir;;
    4) ./ver-site.sh;;
    5) ./publicar.sh sair;;
    0) exit 0;;
    *) echo "Digite um número de 0 a 5.";;
  esac
done

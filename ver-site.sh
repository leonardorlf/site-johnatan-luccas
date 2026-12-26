#!/usr/bin/env bash
# Mostra o site neste computador, sem publicar
cd "$(dirname "$0")/public"
curl -s -o /dev/null http://127.0.0.1:8137/ || { nohup python3 -m http.server 8137 --bind 127.0.0.1 >/dev/null 2>&1 & sleep 1; }
xdg-open http://localhost:8137/ >/dev/null 2>&1

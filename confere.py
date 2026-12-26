#!/usr/bin/env python3
"""Confere o site antes de publicar. Se algo estiver quebrado, a publicação para e o site no ar continua como estava."""
import os,re,subprocess,sys,json
E=[];os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'public'))
for f in('index.html','404.html','painel/index.html','site.js','conteudo.js','estilo.css','estilo-antigo.css','antigo.js'):
    if not os.path.isfile(f) or os.path.getsize(f)<50:E.append('Falta o arquivo '+f)
def le(f):
    try:return open(f,encoding='utf-8').read()
    except Exception as e:E.append(f'{f}: {e}');return ''
for f in('index.html','404.html','painel/index.html'):
    s=le(f);b=os.path.dirname(f)
    for u in re.findall(r'(?:src|href)="([^"#?]+)',s):
        if re.match(r'[a-z]+:|//',u):continue
        c=u.lstrip('/') if u.startswith('/') else os.path.normpath(os.path.join(b,u))
        if u.rstrip('/') in('','.','..'):continue
        if not os.path.exists(c):E.append(f'{f} aponta para um arquivo que não existe: {u}')
    for n,x in enumerate(re.findall(r'<script>(.*?)</script>',s,re.S)):
        r=subprocess.run(['node','--check','-'],input=x,text=True,capture_output=True)
        if r.returncode:E.append(f'{f}, script {n+1}: '+r.stderr.strip()[-300:])
for f in('estilo.css','estilo-antigo.css'):
    s=re.sub(r'/\*.*?\*/','',le(f),flags=re.S)
    if s.count('{')!=s.count('}'):E.append(f'{f}: chaves abertas e fechadas não batem')
    for u in re.findall(r'url\(["\']?([^"\')?#]+)',s):
        if not re.match(r'data:|[a-z]+:|//',u) and not os.path.exists(u.lstrip('/')):E.append(f'{f} aponta para um arquivo que não existe: {u}')
for f in('site.js','conteudo.js','antigo.js'):
    r=subprocess.run(['node','--check',f],capture_output=True,text=True)
    if r.returncode:E.append(f+': '+r.stderr.strip()[-300:])
for a,_,F in os.walk('.'):
    for f in F:
        c=os.path.join(a,f)
        if os.path.getsize(c)>95e6:E.append(f'{c} é grande demais para o GitHub (limite de 100 MB)')
        if re.search(r'(service.?account|chave|credential).*\.json$',f,re.I):E.append(f'{c} parece uma chave secreta. Não pode ficar aqui')
if "window.MIDIA=['https://" not in le('index.html'):E.append('index.html perdeu a lista de endereços dos vídeos (window.MIDIA)')
print('\n'.join('ERRO: '+x for x in E) or 'Tudo certo com o site.');sys.exit(bool(E))

#!/usr/bin/env python3
"""Prepara o site para publicar: versão nova dos arquivos, endereço dos vídeos e trava de segurança (CSP).
Uso: python3 prepara.py PROJETO [email-do-dono]. Quem chama: publicar.sh e .github/workflows/publicar.yml"""
import json,sys,re,hashlib,base64,os,subprocess,time,urllib.request
P=sys.argv[1];DONO=sys.argv[2] if len(sys.argv)>2 else ''
if not re.fullmatch(r'[a-z0-9-]+',P):sys.exit('ID de projeto estranho: '+P)
I='public/index.html';t=open(I,encoding='utf-8').read()

# 1) quem já visitou recebe a mudança na hora
t=re.sub(r'\?v=\d+','?v=%d'%time.time(),t)

# 2) vídeos: saem do GitHub Pages do dono, porque o plano gratuito do Firebase tem limite diário de tráfego.
#    Se o Pages dele ainda não responde, fica o endereço que já estava. A pasta midia/ do próprio site é o plano B.
def repositorio():
    r=os.environ.get('GITHUB_REPOSITORY','')
    if not r:
        try:r=subprocess.run(['git','remote','get-url','origin'],capture_output=True,text=True).stdout.strip()
        except OSError:r=''
        m=re.search(r'github\.com[:/]([\w.-]+/[\w.-]+?)(?:\.git)?$',r);r=m.group(1) if m else ''
    return r
def responde(u):
    try:
        with urllib.request.urlopen(urllib.request.Request(u,method='HEAD',headers={'User-Agent':'site'}),timeout=15) as x:return x.status==200
    except Exception:return False
atual=re.search(r"window\.MIDIA=\['(https://[^']+)',",t);r=repositorio();novo=''
if atual and r:
    dono,nome=r.split('/');base=f'https://{dono.lower()}.github.io/{nome}/public/midia/'
    if base==atual.group(1) or responde(base+'saidinha-celular.mp4'):novo=base
if novo:
    t=t.replace(atual.group(1),novo).replace('href="https://'+atual.group(1).split('/')[2]+'"','href="https://'+novo.split('/')[2]+'"')
fonte=(novo or (atual.group(1) if atual else '')).split('/');fonte='https://'+fonte[2] if len(fonte)>2 else ''
print('Vídeos:',novo or (atual.group(1) if atual else 'pasta do site'))
open(I,'w',encoding='utf-8').write(t)

# 3) trava do navegador: só roda o código do próprio site e dos serviços que ele usa (YouTube, Spotify, Instagram, Google)
def marcas(f):
    s=open(f,encoding='utf-8').read()
    return ' '.join("'sha256-%s'"%base64.b64encode(hashlib.sha256(x.encode()).digest()).decode() for x in re.findall(r'<script>(.*?)</script>',s,re.S))
base="default-src 'self'; base-uri 'none'; object-src 'none'; form-action 'self'; style-src 'self' 'unsafe-inline'; font-src 'self'; img-src 'self' data: https:; upgrade-insecure-requests; "
site=base+"frame-ancestors 'none'; script-src 'self' "+marcas(I)+" https://www.youtube.com https://open.spotify.com https://embed-cdn.spotifycdn.com; media-src 'self' data: "+fonte+"; connect-src 'self' https://firestore.googleapis.com; frame-src https://www.youtube.com https://open.spotify.com https://www.instagram.com"
painel=base+"frame-ancestors 'none'; script-src 'self' "+marcas('public/painel/index.html')+" https://www.gstatic.com https://apis.google.com; connect-src 'self' https:; frame-src 'self' https://*.firebaseapp.com https://*.web.app https://accounts.google.com"
def pagina(u,c):return {"source":u,"headers":[{"key":"Content-Security-Policy","value":c},{"key":"X-Frame-Options","value":"DENY"},{"key":"Cache-Control","value":"no-cache"}]}
F={"hosting":{"public":"public","ignore":["firebase.json","**/.*"],"headers":[
 {"source":"**","headers":[{"key":"X-Content-Type-Options","value":"nosniff"},{"key":"Referrer-Policy","value":"strict-origin-when-cross-origin"},
  {"key":"Strict-Transport-Security","value":"max-age=31536000"},{"key":"Cross-Origin-Opener-Policy","value":"same-origin-allow-popups"},
  {"key":"Permissions-Policy","value":"camera=(), microphone=(), geolocation=(), payment=(), usb=()"}]},
 pagina("/",site),pagina("/index.html",site),pagina("/404.html",site),pagina("/painel/**",painel),
 {"source":"**/*.@(html|js|css|webmanifest)","headers":[{"key":"Cache-Control","value":"no-cache"}]},
 {"source":"/@(fotos|midia)/**","headers":[{"key":"Cache-Control","value":"public,max-age=604800"}]},
 {"source":"/assets/**","headers":[{"key":"Cache-Control","value":"public,max-age=31536000"}]}]},
 "firestore":{"rules":"firestore.rules"}}
if DONO:F["auth"]={"providers":{"googleSignIn":{"oAuthBrandDisplayName":"Johnatan Luccas","supportEmail":DONO,
  "authorizedRedirectUris":[f"https://{P}.web.app/__/auth/handler",f"https://{P}.firebaseapp.com/__/auth/handler"]}}}
json.dump(F,open("firebase.json","w"),indent=2);print('Pronto para publicar em',P)

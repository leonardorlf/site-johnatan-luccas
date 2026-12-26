// Liga um domínio próprio ao site, com a conta que já entrou pelo publicar.sh. Uso: node dominio.js PROJETO dominio.com.br [conferir]
const path=require('path'),L=path.join(__dirname,'.ferramenta/node_modules/firebase-tools/lib');
const {requireAuth}=require(L+'/requireAuth'),auth=require(L+'/auth'),{Client}=require(L+'/apiv2'),{hostingApiOrigin}=require(L+'/api');
const [,,P,D,modo]=process.argv,api=new Client({urlPrefix:hostingApiOrigin(),auth:true,apiVersion:'v1beta1'}),base=`/projects/${P}/sites/${P}/customDomains`;
const pausa=t=>new Promise(r=>setTimeout(r,t)),ver=async d=>{try{return (await api.get(`${base}/${d}`)).body}catch(e){if(e.status===404)return null;throw e}};
async function liga(d,corpo){if(await ver(d))return;await api.post(base,corpo,{queryParams:{customDomainId:d}})}
function linhas(x){const o=[];for(const [lado,q] of [['desired','ADD'],['discovered','REMOVE']])for(const s of (x&&x.requiredDnsUpdates&&x.requiredDnsUpdates[lado])||[])for(const r of s.records||[])if(r.requiredAction===q)o.push([q,r.type,r.domainName.replace(/\.$/,''),r.rdata]);return o}
const host=n=>n===D?'@':n.endsWith('.'+D)?n.slice(0,-D.length-1):n;
(async()=>{
  const conta=auth.getGlobalDefaultAccount();await requireAuth(conta?{user:conta.user,tokens:conta.tokens}:{});
  if(modo!=='conferir'){await liga(D,{});await liga('www.'+D,{redirectTarget:D})}
  let a,w;for(let i=0;i<12;i++){a=await ver(D);w=await ver('www.'+D);if(a&&w&&(a.hostState==='HOST_ACTIVE'||linhas(a).length)&&(w.hostState==='HOST_ACTIVE'||linhas(w).length))break;if(modo==='conferir'&&a)break;await pausa(+process.env.ESPERA||5000)}
  if(!a){console.log('Este domínio ainda não foi ligado ao site.');process.exit(2)}
  const no=x=>x&&x.hostState==='HOST_ACTIVE'&&x.ownershipState==='OWNERSHIP_ACTIVE',cert=x=>x&&x.cert&&x.cert.state==='CERT_ACTIVE';
  if(no(a)&&cert(a)){console.log(`\nPRONTO: https://${D} está no ar.`+(no(w)&&cert(w)?'':' O endereço com www ainda está sendo preparado.'));return}
  const t=[...linhas(a),...linhas(w)],un=[...new Map(t.map(l=>[l.join('|'),l])).values()];
  const tira=un.filter(l=>l[0]==='REMOVE'),poe=un.filter(l=>l[0]==='ADD');
  if(!un.length){console.log('\nOs códigos estão certos. O Google está preparando o cadeado de segurança. Costuma levar algumas horas, no máximo um dia.');return}
  if(tira.length){console.log('\nAPAGUE estas entradas no Gerenciar DNS:');tira.forEach(l=>console.log(`  Tipo ${l[1]}   Host ${host(l[2])}   Destino ${l[3]}`))}
  if(poe.length){console.log('\nADICIONE estas entradas no Gerenciar DNS, uma de cada vez:');poe.forEach((l,i)=>console.log(`\n  ${i+1})  Tipo:     ${l[1]}\n      Host:     ${host(l[2])}\n      Destino:  ${l[3]}`))}
})().catch(e=>{const m=String(e.message||e);console.log(/authenticat|login|credential/i.test(m)?'A conta dele não está mais neste computador. Escolha a opção 1 e entre de novo.':'O Google respondeu com um erro: '+m);process.exit(1)});

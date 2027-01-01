"""bouw.py vragen.json uit.html: keuzemenu met afspeelknoppen. vraag: {id, t, uitleg, rijen: [{naam, wat, geluid}], knoppen: [..]}"""
import sys,json,struct,zlib,subprocess,html,os
d=json.load(open(sys.argv[1])); uit=os.path.abspath(sys.argv[2]); png_p=uit[:-5]+'.png'; e=html.escape; clips=[]
def enc(p): clips.append(subprocess.run(['ffmpeg','-v','error','-i',p,'-map_metadata','-1','-ac','1','-ar','48000','-c:a','libopus','-b:a','64k','-f','ogg','-'],capture_output=True,check=True).stdout); return len(clips)-1
B=[]
for q in d['vragen']:
    B.append(f"<section><h3>{e(q['t'])}</h3>"+(f"<p>{e(q['uitleg'])}</p>" if q.get('uitleg') else ''))
    for r in q.get('rijen',[]):
        a=f"<button class='sp' data-k='{enc(r['geluid'])}' aria-label='Speel {e(r['naam'])}'>▶</button>"
        B.append(f"<div class='r'>{a}<div class='w'><b>{e(r['naam'])}</b><span>{e(r['wat'])}</span></div>"+("" if r.get('alleen') else f"<button class='pk' data-n='{e(q['id'])}' data-v='{e(r['naam'])}'>Kies</button>")+"</div>")
    if q.get('bord'):
        B.append("<div class='bord'>"+''.join(f"<div class='let'><button class='sp' data-t='{e(k)}' data-k='{enc(g)}' aria-label='Speel {e(k)}'>{e(k)}</button><button class='raar' data-n='{e(q['id'])}' data-v='{e(k)}' aria-label='{e(k)} klinkt raar'>raar</button></div>" for k,g in q['bord'])+"</div>")
    B.append("<div class='p'>"+''.join(f"<button class='pk' data-n='{e(q['id'])}' data-v='{e(o)}'>{e(o)}</button>" for o in q.get('knoppen',[]))+f"<input data-n='{e(q['id'])}' placeholder='of schrijf zelf iets' aria-label='Zelf iets schrijven'></div></section>")
def ch(t,x): return struct.pack('>I',len(x))+t+x+struct.pack('>I',zlib.crc32(t+x)&0xffffffff)
png=b'\x89PNG\r\n\x1a\n'+ch(b'IHDR',struct.pack('>IIBBBBB',1,1,8,2,0,0,0))
for k,x in enumerate(clips): png+=ch(b'auDi',str(k).encode()+b'\0'+x)
open(png_p,'wb').write(png+ch(b'IDAT',zlib.compress(b'\0\0\0\0'))+ch(b'IEND',b''))
css="""body{font-family:var(--font-sans);font-size:14px;line-height:1.4;color:var(--foreground);margin:0}section{padding:14px 0;border-top:1px solid var(--border)}section:first-child{border-top:0;padding-top:0}
h3{font-size:15px;margin:0 0 2px}p{margin:0 0 8px;color:var(--muted-foreground);font-size:13px}.r{display:flex;align-items:center;gap:10px;padding:5px 0}.w{flex:1;min-width:0}.w span{display:block;color:var(--muted-foreground);font-size:13px}
button{font:inherit;font-size:13px;color:var(--foreground);background:transparent;border:1px solid var(--border);border-radius:var(--radius,6px);padding:6px 12px;cursor:pointer;min-height:36px}button.sp{width:40px;padding:0;flex:none}
button.on{background:var(--primary);color:var(--primary-foreground);border-color:var(--primary)}button.sp.on{background:var(--info,var(--primary));border-color:transparent}button:focus-visible,input:focus-visible,textarea:focus-visible{outline:2px solid var(--ring);outline-offset:2px}
.bord{display:grid;grid-template-columns:repeat(auto-fill,minmax(62px,1fr));gap:10px 8px;margin:8px 0}.let{display:flex;flex-direction:column;gap:3px}.let .sp{width:100%;height:44px;font-size:19px;font-weight:600}.let .raar{font-size:12px;padding:2px 0;min-height:28px;color:var(--muted-foreground)}.let .raar.on{background:var(--destructive);border-color:var(--destructive);color:var(--destructive-foreground,#fff)}
.p{display:flex;flex-wrap:wrap;gap:6px;margin-top:6px}input{font:inherit;font-size:13px;color:var(--foreground);background:transparent;border:1px dashed var(--border);border-radius:var(--radius,6px);padding:6px 9px;flex:1 1 160px;min-width:140px}
textarea{width:100%;box-sizing:border-box;font-family:var(--font-mono);font-size:13px;background:var(--card);color:var(--foreground);border:1px solid var(--border);border-radius:var(--radius,6px);padding:8px;margin:6px 0}"""
js="""(function(){var u="@PNG@",b=atob(u.slice(u.indexOf(',')+1)),n=b.length,i=8,m={};
while(i+8<=n){var L=((b.charCodeAt(i)<<24)>>>0)+(b.charCodeAt(i+1)<<16)+(b.charCodeAt(i+2)<<8)+b.charCodeAt(i+3),t=b.substr(i+4,4);if(t==='auDi'){var d=b.substr(i+8,L),z=d.indexOf(String.fromCharCode(0)),r=d.slice(z+1),a=new Uint8Array(r.length);for(var j=0;j<r.length;j++)a[j]=r.charCodeAt(j);m[d.slice(0,z)]=a;}i+=12+L;}
var cur=null,cb=null,ok=0;function uitzet(){if(cur){cur.pause();cur.currentTime=0;cb.classList.remove('on');cb.textContent=cb.dataset.t||'\\u25B6';cur=null;}}
document.querySelectorAll('.sp').forEach(function(s){var a=new Audio(URL.createObjectURL(new Blob([m[s.dataset.k]],{type:'audio/ogg'})));a.preload='metadata';a.onloadedmetadata=function(){ok++;};a.onended=uitzet;s.onclick=function(){var zelfde=cur===a;uitzet();if(!zelfde){cur=a;cb=s;s.classList.add('on');if(!s.dataset.t)s.textContent='\\u25A0';a.play();}};});
var P={},W={},R={},o=document.getElementById('uit'),ids=@IDS@;function upd(){var x=[];ids.forEach(function(q){var v=[];if(P[q])v.push(P[q]);if(R[q]&&R[q].length)v.push('raar: '+R[q].join(' '));if(W[q])v.push(W[q]);if(v.length)x.push(q+' = '+v.join(' + '));});o.value=x.length?'Los: '+x.join('; '):'(nog niets gekozen)';}
document.querySelectorAll('.pk').forEach(function(k){k.onclick=function(){var q=k.dataset.n,v=k.dataset.v;P[q]=P[q]===v?null:v;document.querySelectorAll('.pk[data-n="'+q+'"]').forEach(function(x){var aan=x.dataset.v===P[q];x.classList.toggle('on',aan);x.setAttribute('aria-pressed',aan);if(x.closest('.r'))x.textContent=aan?'Gekozen':'Kies';});upd();};});
document.querySelectorAll('.raar').forEach(function(k){k.onclick=function(){var q=k.dataset.n,v=k.dataset.v,l=R[q]=R[q]||[],i=l.indexOf(v);if(i<0)l.push(v);else l.splice(i,1);k.classList.toggle('on',i<0);k.setAttribute('aria-pressed',i<0);upd();};});
document.querySelectorAll('input').forEach(function(t){t.oninput=function(){W[t.dataset.n]=t.value.trim();upd();};});
document.getElementById('kop').onclick=function(){var k=this;o.select();var af=function(){k.textContent='Gekopieerd';setTimeout(function(){k.textContent='Kopieer';},1500);};var oud=function(){if(document.execCommand('copy'))af();else k.textContent='Kopieer zelf de tekst hierboven';};try{navigator.clipboard.writeText(o.value).then(af,oud);}catch(x){oud();}};upd();
setTimeout(function(){console.log('clips',Object.keys(m).length,'speelbaar',ok);},1500);})();""".replace('@PNG@',png_p).replace('@IDS@',json.dumps([q['id'] for q in d['vragen']]))
open(uit,'w').write(f"<!doctype html><html lang='nl'><head><meta charset='utf-8'><style>{css}</style></head><body>{''.join(B)}<section><h3>Jouw keuze</h3><p>Kopieer deze regel en plak hem in de chat. Wat je openlaat, vraag ik later nog eens.</p><textarea id='uit' readonly rows='3' aria-label='Jouw keuze'></textarea><button id='kop'>Kopieer</button></section><script>{js}</script></body></html>")
print(len(clips),'clips',sum(map(len,clips))//1024,'KB')

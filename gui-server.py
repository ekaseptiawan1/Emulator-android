#!/usr/bin/env python3
"""Local-only profile dashboard, read-only system and log monitoring."""
import json, os, re, subprocess, shutil, platform, base64, binascii, hmac
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
from urllib.parse import urlparse, parse_qs

BASE=Path(os.environ.get("ANDROIDVM_HOME", str(Path.home()/"AndroidVM")))
VM_DIR=BASE/"VMs"; ISO_DIR=BASE/"ISO"; LOG_DIR=BASE/"logs"
for p in (VM_DIR,ISO_DIR,LOG_DIR): p.mkdir(parents=True,exist_ok=True)
NAME_RE=re.compile(r"^[A-Za-z0-9_-]{1,40}$")
PAGE=r"""<!doctype html><html lang="id"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Android VM</title><style>
body{font-family:system-ui;background:#111827;color:#e5e7eb;margin:0;padding:20px}main{max-width:850px;margin:auto}section{background:#1f2937;padding:18px;border-radius:12px;margin:16px 0}input,button,select{padding:10px;border-radius:8px;border:1px solid #4b5563;margin:5px;background:#111827;color:#eee}button{cursor:pointer;background:#2563eb}.delete{background:#b91c1c}.vm{border-bottom:1px solid #475569;padding:12px 0}.muted{color:#9ca3af}#msg{white-space:pre-wrap}pre{white-space:pre-wrap;overflow-wrap:anywhere;background:#111827;padding:12px;border-radius:8px;max-height:420px;overflow:auto}
</style><main><h1>Android VM</h1><p class="muted">Dashboard lokal. Profil dan disk kosong; belum menjalankan guest.</p>
<section><h2>Buat profil</h2><form id="create"><input name="name" placeholder="Nama profil" required pattern="[A-Za-z0-9_-]{1,40}"><input name="ram" type="number" min="512" max="4096" value="1024" required><input name="cpu" type="number" min="1" max="4" value="1" required><input name="disk" type="number" min="4" max="64" value="8" required><button>Buat</button></form><small>RAM MB • CPU • Disk GB</small></section>
<section><h2>Status perangkat</h2><div id="system">Memuat...</div><button onclick="loadSystem()">Refresh status</button></section><section><h2>Kesiapan QEMU</h2><div id="readiness">Memuat...</div><button onclick="loadReadiness()">Periksa kesiapan</button><p class="muted">Pemeriksaan read-only. Tidak menjalankan VM atau mengubah konfigurasi host.</p></section><section><h2>Status sesi VM</h2><div id="sessions">Memuat...</div><button onclick="loadSessions()">Refresh sesi</button><p class="muted">Status berdasarkan catatan PID; proses hidup belum tentu QEMU/guest.</p></section><section><h2>Profil</h2><div id="list">Memuat...</div><button onclick="load()">Refresh</button></section><section><h2>Media ISO</h2><div id="isos">Memuat...</div><button onclick="loadIsos()">Refresh ISO</button></section>
<section><h2>Monitoring log</h2><select id="logname"></select><button onclick="loadLog()">Tampilkan log</button><div id="logview"><pre>Log belum dimuat.</pre></div><p class="muted">Menampilkan 100 baris terakhir file log profil; read-only.</p></section><section><h2>Pesan</h2><div id="msg"></div></section>
<script>
async function loadReadiness(){try{let r=await fetch("/api/readiness");let j=await r.json();document.getElementById("readiness").innerHTML=j.checks.map(x=>"<div>"+(x.ok?"✓ ":"• ")+x.label+": "+x.detail+"</div>").join("")+"<p><b>"+j.summary+"</b></p>";}catch(e){document.getElementById("readiness").textContent="Pemeriksaan tidak dapat dimuat.";}}\nasync function loadSystem(){try{let r=await fetch("/api/system");let j=await r.json();document.getElementById("system").innerHTML="OS: "+j.os+"<br>Arsitektur: "+j.arch+"<br>CPU logis: "+j.cpu_count+"<br>Load average (1/5/15 menit): "+j.load_average+"<br>Uptime: "+j.uptime+"<br>Memori: "+j.memory+"<br>Storage AndroidVM: "+j.storage;}catch(e){document.getElementById("system").textContent="Status tidak dapat dimuat.";}}
async function load(){let r=await fetch('/api/vms');let j=await r.json();let el=document.getElementById('list');el.innerHTML=j.vms.length?j.vms.map(v=>'<div class="vm"><b>'+v.name+'</b><br>RAM '+v.ram+' MB • CPU '+v.cpu+' • Disk '+v.disk+' GB<br><small>'+v.disk_info+'</small><br><button class="delete" onclick="del(\''+v.name+'\')">Hapus profil</button></div>').join(''):'Belum ada profil.';let s=document.getElementById('logname');s.innerHTML=j.vms.map(v=>'<option>'+v.name+'</option>').join('');}
async function loadSessions(){let r=await fetch("/api/sessions");let j=await r.json();document.getElementById("sessions").innerHTML=j.items.length?j.items.map(v=>"<div class=vm><b>"+v.name+"</b><br>"+v.status+(v.pid?" • PID "+v.pid:"")+"</div>").join(""):"Belum ada profil."; }\nasync function loadIsos(){let r=await fetch('/api/isos');let j=await r.json();document.getElementById('isos').innerHTML=j.files.length?j.files.map(v=>'<div class="vm"><b>'+v.name+'</b><br><small>'+v.size+' • SHA256: '+v.sha256+'</small></div>').join(''):'Folder ISO kosong.'}
async function loadLog(){let n=document.getElementById('logname').value;if(!n)return;let r=await fetch('/api/log?name='+encodeURIComponent(n));let j=await r.json();document.getElementById('logview').innerHTML='<pre></pre>';document.querySelector('#logview pre').textContent=j.message||j.log||'';}
document.getElementById('create').onsubmit=async e=>{e.preventDefault();let f=new FormData(e.target);let r=await fetch('/api/create',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(Object.fromEntries(f))});let j=await r.json();document.getElementById('msg').textContent=j.message;load()};
async function del(name){if(!confirm('Hapus profil '+name+' dan disk virtualnya?'))return;let r=await fetch('/api/delete',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({name})});let j=await r.json();document.getElementById('msg').textContent=j.message;load()}
load();loadIsos();loadSystem();loadSessions();loadReadiness();setInterval(loadSystem,15000);setInterval(loadSessions,15000);
</script></main></html>"""
class Handler(BaseHTTPRequestHandler):
 def _auth_required(self):
  return bool(os.environ.get("GUI_AUTH_USER") or os.environ.get("GUI_AUTH_PASSWORD"))
 def _authorized(self):
  user=os.environ.get("GUI_AUTH_USER","")
  password=os.environ.get("GUI_AUTH_PASSWORD","")
  if not user or not password:return False
  header=self.headers.get("Authorization","")
  if not header.startswith("Basic "):return False
  try:
   raw=base64.b64decode(header[6:],validate=True).decode("utf-8")
   supplied_user, supplied_password=raw.split(":",1)
  except (ValueError, UnicodeDecodeError, binascii.Error):return False
  return hmac.compare_digest(supplied_user,user) and hmac.compare_digest(supplied_password,password)
 def _auth_gate(self,mutating=False):
  if not self._auth_required():return True
  if not self._authorized():
   self.send_response(401);self.send_header("WWW-Authenticate",'Basic realm="AndroidVM Admin", charset="UTF-8"');self.send_header("Cache-Control","no-store");self.end_headers()
   return False
  if mutating:
   origin=self.headers.get("Origin","")
   host=self.headers.get("Host","")
   if not origin or not host or urlparse(origin).netloc.lower()!=host.lower():
    self.send(403,{"message":"Origin tidak cocok; permintaan ditolak."});return False
   if self.headers.get_content_type()!="application/json":
    self.send(415,{"message":"Content-Type harus application/json"});return False
  return True
 def send(self,code,obj,ctype="application/json"):
  data=obj.encode() if isinstance(obj,str) else json.dumps(obj).encode()
  self.send_response(code);self.send_header("Content-Type",ctype);self.send_header("Content-Length",str(len(data)));self.end_headers();self.wfile.write(data)
 def do_GET(self):
  if not self._auth_gate():return
  route=urlparse(self.path).path
  if route=="/":return self.send(200,PAGE,"text/html; charset=utf-8")
  if route=="/api/readiness":
   checks=[]
   qemu=shutil.which("qemu-system-x86_64") or shutil.which("qemu-system-aarch64")
   checks.append({"label":"QEMU system emulator","ok":bool(qemu),"detail":qemu or "belum terpasang"})
   qimg=shutil.which("qemu-img")
   checks.append({"label":"qemu-img","ok":bool(qimg),"detail":qimg or "belum terpasang"})
   kvm=Path("/dev/kvm")
   kvm_ok=kvm.exists() and os.access(kvm,os.R_OK|os.W_OK)
   kvm_detail="tersedia dan dapat diakses oleh service" if kvm_ok else ("ada, tetapi service tidak memiliki izin baca/tulis" if kvm.exists() else "tidak tersedia; KVM tidak terdeteksi")
   checks.append({"label":"Akses KVM","ok":kvm_ok,"detail":kvm_detail})
   iso_count=sum(1 for f in ISO_DIR.iterdir() if f.is_file() and f.suffix.lower()==".iso")
   checks.append({"label":"Media ISO","ok":iso_count>0,"detail":str(iso_count)+" file ISO ditemukan"})
   profile_count=sum(1 for d in VM_DIR.iterdir() if d.is_dir() and (d/"config").is_file())
   checks.append({"label":"Profil VM","ok":profile_count>0,"detail":str(profile_count)+" profil tercatat"})
   ready=all(x["ok"] for x in checks[:3])
   summary="Host memiliki komponen dasar QEMU/KVM; kompatibilitas guest Android tetap perlu diuji." if ready else "Host belum memenuhi semua prasyarat dasar QEMU/KVM."
   return self.send(200,{"checks":checks,"summary":summary})
  if route=="/api/system":
   try:
    secs=int(float(Path("/proc/uptime").read_text().split()[0]));up=f"{secs//86400} hari {(secs%86400)//3600} jam {(secs%3600)//60} menit"
   except Exception:up="tidak tersedia"
   try:
    mem=Path("/proc/meminfo").read_text();total=int(re.search(r"MemTotal:\s+(\d+)",mem).group(1));free=int(re.search(r"MemAvailable:\s+(\d+)",mem).group(1));memory=f"{free//1024} MB tersedia dari {total//1024} MB"
   except Exception:memory="tidak tersedia"
   try:storage=f"{shutil.disk_usage(BASE).free//(1024**3)} GB tersedia"
   except Exception:storage="tidak tersedia"
   try:loadavg=" / ".join(f"{x:.2f}" for x in os.getloadavg())\n   except (AttributeError,OSError):loadavg="tidak tersedia"\n   return self.send(200,{"os":platform.system(),"arch":platform.machine(),"cpu_count":os.cpu_count() or "tidak tersedia","load_average":loadavg,"uptime":up,"memory":memory,"storage":storage})
  if route=="/api/vms":
   items=[]
   for d in sorted(VM_DIR.iterdir()):
    cfg=d/"config"
    if not d.is_dir() or not cfg.is_file():continue
    vals={}
    for line in cfg.read_text(errors="ignore").splitlines():
     if "=" in line:k,v=line.split("=",1);vals[k]=v.strip().strip('"')
    disk=d/"disk.qcow2";info="disk absent"
    if disk.exists():
     try:info=subprocess.check_output(["qemu-img","info",str(disk)],stderr=subprocess.STDOUT,text=True,timeout=3).splitlines()[1].strip()
     except Exception:info="disk image tersedia"
    items.append(dict(name=d.name,ram=vals.get("RAM","?"),cpu=vals.get("CPU","?"),disk=vals.get("DISK","?"),disk_info=info))
   return self.send(200,{"vms":items})
  if route=="/api/sessions":
   items=[]
   for d in sorted(VM_DIR.iterdir()):
    if not d.is_dir() or not (d/"config").is_file():continue
    n=d.name;pf=LOG_DIR/(n+".pid");status="belum tercatat";pid=None
    if pf.is_file():
     try:
      raw=pf.read_text().strip()
      if raw.isdigit():
       pid=int(raw)
       try:os.kill(pid,0);status="PID hidup (belum diverifikasi sebagai VM)"
       except ProcessLookupError:status="catatan PID stale";pid=None
       except PermissionError:status="proses ada, izin terbatas"
      else:status="format PID tidak valid";pid=None
     except Exception:status="catatan PID tidak dapat dibaca";pid=None
    items.append({"name":n,"status":status,"pid":pid})
   return self.send(200,{"items":items})
  if route=="/api/isos":
   items=[]
   for f in sorted(ISO_DIR.iterdir()):
    if f.is_file() and f.suffix.lower()==".iso":
     try:size=subprocess.check_output(["du","-h",str(f)],text=True).split()[0];digest=subprocess.check_output(["sha256sum",str(f)],text=True).split()[0]
     except Exception:size="?";digest="tidak tersedia"
     items.append(dict(name=f.name,size=size,sha256=digest))
   return self.send(200,{"files":items})
  if route=="/api/log":
   n=parse_qs(urlparse(self.path).query).get("name",[""])[0]
   if not NAME_RE.fullmatch(n):return self.send(400,{"message":"Nama profil tidak valid"})
   p=LOG_DIR/(n+".log")
   if not p.is_file():return self.send(200,{"message":"Log untuk profil ini belum tersedia."})
   try:lines=p.read_text(errors="replace").splitlines()[-100:]
   except Exception:return self.send(500,{"message":"Log tidak dapat dibaca."})
   return self.send(200,{"log":"\n".join(lines)})
  return self.send(404,{"message":"Not found"})
 def do_POST(self):
  if not self._auth_gate(mutating=True):return
  route=urlparse(self.path).path
  try:data=json.loads(self.rfile.read(int(self.headers.get("Content-Length",0))))
  except Exception:return self.send(400,{"message":"JSON tidak valid"})
  name=str(data.get("name",""))
  if not NAME_RE.fullmatch(name):return self.send(400,{"message":"Nama profil tidak valid"})
  d=VM_DIR/name
  if route=="/api/create":
   try:ram=int(data.get("ram"));cpu=int(data.get("cpu"));size=int(data.get("disk"))
   except Exception:return self.send(400,{"message":"Parameter numerik tidak valid"})
   if not(512<=ram<=4096 and 1<=cpu<=4 and 4<=size<=64):return self.send(400,{"message":"Nilai di luar rentang"})
   if d.exists():return self.send(409,{"message":"Profil sudah ada"})
   if not shutil.which("qemu-img"):return self.send(400,{"message":"qemu-img tidak tersedia"})
   d.mkdir()
   try:
    subprocess.run(["qemu-img","create","-f","qcow2",str(d/"disk.qcow2"),str(size)+"G"],check=True,timeout=30)
    (d/"config").write_text("NAME="+name+"\nRAM="+str(ram)+"\nCPU="+str(cpu)+"\nDISK="+str(size)+"\n")
    return self.send(200,{"message":"Profil dan disk kosong dibuat; belum ada OS guest."})
   except Exception:
    shutil.rmtree(d,ignore_errors=True);return self.send(500,{"message":"Gagal membuat disk"})
  if route=="/api/delete":
   if not d.is_dir() or not (d/"config").exists():return self.send(404,{"message":"Profil tidak ditemukan"})
   shutil.rmtree(d);return self.send(200,{"message":"Profil dan disk dihapus"})
  return self.send(404,{"message":"Not found"})
 def log_message(self,*args):pass
if __name__=="__main__":
 if bool(os.environ.get("GUI_AUTH_USER")) != bool(os.environ.get("GUI_AUTH_PASSWORD")):
  raise SystemExit("GUI_AUTH_USER dan GUI_AUTH_PASSWORD harus diatur bersama.")
 HOST=os.environ.get("GUI_HOST","127.0.0.1"); PORT=int(os.environ.get("GUI_PORT","8765"))
 print(f"GUI: http://{HOST}:{PORT} (Ctrl+C untuk berhenti)")
 HTTPServer((HOST,PORT),Handler).serve_forever()

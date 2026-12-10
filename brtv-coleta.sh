#!/bin/sh
# brtv-coleta.sh — coleta da TVBox para a perícia do Brasil TV.
# Roda em Ubuntu E em Android. Do pendrive FAT32, sem argumentos:
#   Ubuntu:  sh /media/$USER/PENDRIVE/brtv-coleta.sh      (ou bash ...)
#   Android: sh /storage/XXXX-XXXX/brtv-coleta.sh
#   adb:     adb push brtv-coleta.sh /data/local/tmp/ && adb shell sh /data/local/tmp/brtv-coleta.sh
# Opcional: pendrive com github-token.txt (gh auth token > github-token.txt) -> sobe no GitHub sozinho.
# Saída: BRTV_BOX_<data>/ + .tar.gz + MANIFESTO.txt no pendrive e, se der, em github.com/cfigueiroa/tv-globinho-box.

PKG=com.interactive.brasiliptv
PKG2=com.swl.classichtvmarket
REPO=cfigueiroa/tv-globinho-box
TS=$(date +%Y%m%d_%H%M)
NOPUSH=0; PEND_ARG=""; TOKEN_ARG=""
for a in "$@"; do case "$a" in
  --no-push) NOPUSH=1;; --token=*) TOKEN_ARG=${a#--token=};; *) [ -z "$PEND_ARG" ] && PEND_ARG="$a";; esac; done

say(){ echo ""; echo ">>> $*"; }
log(){ echo "[$(date +%H:%M:%S)] $*" >> "$OUT/00-log.txt"; echo "    $*"; }

# ---------- plataforma ----------
ANDROID=0; [ -f /system/build.prop ] && ANDROID=1
if [ "$ANDROID" = 1 ]; then SU=""; for c in "su 0" "su -c" "su"; do $c id 2>/dev/null | grep -q 'uid=0' && { SU="$c"; break; }; done
  run(){ if [ -n "$SU" ]; then $SU sh -c "$1"; else sh -c "$1"; fi; }
  SDB=/sdcard
else
  SU=""; [ "$(id -u)" = 0 ] && SU="sudo"
  run(){ if [ -n "$SU" ]; then $SU sh -c "$1"; else sh -c "$1"; fi; }
  SDB=""
fi

# ---------- pendrive ----------
writ(){ [ -d "$1" ] && touch "$1/.brtv-t" 2>/dev/null && { rm -f "$1/.brtv-t"; return 0; }; return 1; }
find_pend(){
  for d in /media/$USER/*/ /media/*/ /run/media/$USER/*/ /run/media/*/*/ /Volumes/*/ /mnt/usb*/ /mnt/*/ /storage/*/ /mnt/media_rw/*/; do
    case "$d" in *emulated*) continue;; esac
    writ "$d" && { echo "${d%/}"; return 0; }
  done
  [ "$ANDROID" = 1 ] && { writ /sdcard && { echo /sdcard; return 0; }; }
  return 1
}
PEND="$PEND_ARG"; [ -n "$PEND" ] || PEND=$(find_pend)
if [ -z "$PEND" ]; then say "PENDRIVE NÃO ACHADO. Encaixe o FAT32 e rode de novo, ou passe o caminho: sh $0 /caminho"; exit 1; fi
PEND=${PEND%/}; OUT="$PEND/BRTV_BOX_$TS"; mkdir -p "$OUT" || { say "Não escrevi em $PEND"; exit 1; }
say "SAÍDA: $OUT"
log "plataforma: $([ $ANDROID = 1 ] && echo android || echo linux) | root: ${SU:-não} | pendrive: $PEND"

copy(){ [ -e "$1" ] || { log "  falta: $1"; return 1; }; mkdir -p "$OUT/$2" 2>/dev/null; cp -R "$1" "$OUT/$2/" 2>/dev/null || cat "$1" > "$OUT/$2/$(basename "$1")" 2>/dev/null; log "  ok: $1"; }
sh_out(){ run "$1" > "$OUT/$2" 2>&1; log "  ok: $2"; }

# ---------- 1. segredos (destravam os 430 blobs) ----------
log "== 1. segredos =="
if [ "$ANDROID" = 1 ]; then
  copy $SDB/.properties sdcard/; copy $SDB/.config sdcard/; copy $SDB/Android/.config sdcard/
  copy /system/etc/.UCERT system/
else
  for f in "$HOME/.properties" "$HOME/.config" "$SDB/.properties"; do copy "$f" home/ 2>/dev/null; done
fi

# ---------- 2. app: onde quer que esteja ----------
log "== 2. arquivos do app =="
if [ "$ANDROID" = 1 ]; then
  copy $SDB/Android/data/$PKG android-data/; copy $SDB/Android/data/$PKG2 android-data/
  copy $SDB/Android/obb/$PKG android-obb/
  [ -n "$SU" ] && { copy /data/data/$PKG data/; copy /data/data/$PKG2 data/; }
  PID=$(run "pidof $PKG" | tr -d '\r'); [ -n "$PID" ] && { run "cat /proc/$PID/maps" > "$OUT/proc-maps.txt" 2>/dev/null; log "  proc-maps.txt (pid $PID)"; }
else
  # Ubuntu: procura o pacote em qualquer lugar (waydroid, docker, android-x86, adb)
  for d in $(run "find / -xdev -maxdepth 8 -type d -name '$PKG' 2>/dev/null | head -5"); do
    log "  achou $d"; copy "$d" "ubuntu/"
    p=$(dirname "$d"); copy "$p" "ubuntu-parent/" 2>/dev/null
  done
  command -v adb >/dev/null 2>&1 && { adb devices > "$OUT/adb-devices.txt" 2>&1
    for s in $(adb devices | awk 'NR>1 && $2=="device"{print $1}'); do
      adb -s "$s" shell "pidof $PKG" > "$OUT/adb-pid.txt" 2>&1
      adb -s "$s" shell getprop > "$OUT/adb-getprop.txt" 2>&1
      adb -s "$s" shell "dumpsys package $PKG" > "$OUT/adb-dumpsys-$PKG.txt" 2>&1
      adb -s "$s" shell logcat -d -v threadtime -b all > "$OUT/adb-logcat.txt" 2>&1
      adb -s "$s" shell "pm path $PKG; pm path $PKG2" > "$OUT/adb-pm-path.txt" 2>&1
      log "  adb $s coletado"
    done; }
fi

# ---------- 3. sistema ----------
log "== 3. sistema =="
if [ "$ANDROID" = 1 ]; then
  sh_out "getprop" props.txt
  sh_out "pm list packages -f -3" packages-3.txt
  sh_out "dumpsys package $PKG" dumpsys-$PKG.txt
  sh_out "dumpsys package $PKG2" dumpsys-$PKG2.txt
  sh_out "logcat -d -v threadtime -b all" logcat-all.txt
  sh_out "logcat -d -b crash" logcat-crash.txt
  sh_out "settings list global" settings-global.txt
  sh_out "ip addr" net-addr.txt
else
  sh_out "uname -a" uname.txt; sh_out "cat /etc/os-release" os-release.txt
  sh_out "ip addr" net-addr.txt; sh_out "df -h" df.txt; sh_out "free" free.txt
  sh_out "ps aux" ps.txt
  sh_out "docker ps -a" docker-ps.txt 2>/dev/null
  sh_out "which adb && adb version" adb.txt 2>/dev/null
fi

# ---------- 4. APKs ----------
log "== 4. APKs =="
mkdir -p "$OUT/apks"
if [ "$ANDROID" = 1 ]; then
  for p in "$PKG" "$PKG2"; do run "pm path $p" | sed 's/^package://' | tr -d '\r' | while read -r apk; do [ -n "$apk" ] && { cp "$apk" "$OUT/apks/" 2>/dev/null || cat "$apk" > "$OUT/apks/$(basename "$apk")"; log "  ok: $apk"; }; done; done
else
  for d in $(run "find / -xdev -maxdepth 8 -name '*.apk' 2>/dev/null | grep -i -e brasil -e interactive -e classichtv -e swl | head -10"); do cp "$d" "$OUT/apks/" 2>/dev/null && log "  ok: $d"; done
fi

# ---------- 5. manifesto + tar ----------
log "== 5. manifesto =="
( cd "$OUT" && find . -type f ! -name MANIFESTO.txt -exec sha256sum {} \; | sort -k2 > MANIFESTO.txt )
log "  MANIFESTO.txt: $(wc -l < "$OUT/MANIFESTO.txt") arquivos"
TGZ="$PEND/BRTV_BOX_$TS.tar.gz"
if command -v tar >/dev/null 2>&1; then ( cd "$PEND" && tar -czf "$TGZ" "BRTV_BOX_$TS" ) && log "  $TGZ"; fi
sync; sleep 1; sync

# ---------- 6. GitHub ----------
if [ "$NOPUSH" != 1 ]; then
  log "== 6. GitHub =="
  TOKEN="$TOKEN_ARG"
  [ -z "$TOKEN" ] && [ -n "$GH_TOKEN" ] && TOKEN="$GH_TOKEN"
  [ -z "$TOKEN" ] && command -v gh >/dev/null 2>&1 && TOKEN=$(gh auth token 2>/dev/null)
  [ -z "$TOKEN" ] && [ -f "$PEND/github-token.txt" ] && TOKEN=$(tr -d ' \r\n' < "$PEND/github-token.txt")
  [ -z "$TOKEN" ] && [ -f "$HOME/.github-token" ] && TOKEN=$(tr -d ' \r\n' < "$HOME/.github-token")
  [ -z "$TOKEN" ] && [ "$ANDROID" = 1 ] && [ -f "$SDB/github-token.txt" ] && TOKEN=$(tr -d ' \r\n' < "$SDB/github-token.txt")
  if [ -z "$TOKEN" ]; then
    log "  sem token: fica só no pendrive (gh auth token > $PEND/github-token.txt e rode de novo)"
  elif command -v git >/dev/null 2>&1; then
    T="$PEND/.brtv-push"; rm -rf "$T"; git clone -q --depth 1 "https://x-access-token:$TOKEN@github.com/$REPO.git" "$T" 2>/dev/null && {
      rm -rf "$T/BRTV_BOX_$TS"; cp -R "$OUT" "$T/"; ( cd "$T" && git add -A && git -c user.email=pericia@tvbox -c user.name="TVBox" commit -qm "TVBox: BRTV_BOX_$TS" && git push -q origin HEAD ) && say "SUBIU NO GITHUB: https://github.com/$REPO/tree/main/BRTV_BOX_$TS" || log "  push falhou"
    } || log "  clone falhou (repo $REPO existe? token com scope repo?)"
  elif command -v curl >/dev/null 2>&1; then
    RID=$(curl -s -X POST -H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github+json" "https://api.github.com/repos/$REPO/releases" -d "{\"tag_name\":\"box-$TS\",\"name\":\"TVBox $TS\"}" | grep -o '"id": *[0-9]*' | head -1 | grep -o '[0-9]*')
    if [ -n "$RID" ] && [ -f "$TGZ" ]; then
      curl -s -X POST -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/gzip" --data-binary "@$TGZ" "https://api.github.com/repos/$REPO/releases/$RID/assets?name=$(basename "$TGZ")" > "$OUT/upload.json" 2>&1
      curl -s -X POST -H "Authorization: Bearer $TOKEN" -H "Content-Type: text/plain" --data-binary "@$OUT/MANIFESTO.txt" "https://api.github.com/repos/$REPO/releases/$RID/assets?name=MANIFESTO.txt" >> "$OUT/upload.json" 2>&1
      say "SUBIU NO GITHUB: https://github.com/$REPO/releases/tag/box-$TS"
    else log "  release/asset falhou (veja upload.json)"; fi
  else log "  sem git nem curl"; fi
fi

say "PRONTO. $OUT"
[ -n "$TOKEN" ] && [ "$NOPUSH" != 1 ] && say "Também em https://github.com/$REPO" || say "Leve o pendrive (ou me dê ssh/adb na box que eu puxo)."
echo "$OUT"

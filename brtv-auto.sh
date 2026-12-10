#!/bin/sh
# brtv-auto.sh — roda a coleta quando o pendrive BRTV é plugado.
# Dispara pelo udev (99-brtv.rules) com o devname, ou à mão:
#   sh /media/$USER/BRTV/brtv-auto.sh
# Espera até 30 s o ponto de montagem, roda brtv-coleta.sh, faz sync, grava
# BRTV-PRONTO.txt na raiz do pendrive e tenta desligar/ejetar o device.
# Para rodar de novo: apague BRTV-PRONTO.txt e replugue (ou chame à mão).

LABEL=BRTV
DEV=$1
MNT=""
i=0

# 1. espera até 30 s a montagem aparecer (BRTV_MNT pula a espera: teste/manual)
if [ -n "${BRTV_MNT:-}" ] && [ -f "$BRTV_MNT/brtv-coleta.sh" ]; then
  MNT=$BRTV_MNT
fi
while [ -z "$MNT" ] && [ "$i" -lt 30 ]; do
  for d in /media/*/"$LABEL" /media/"$USER"/"$LABEL" /media/"$LABEL" /run/media/*/"$LABEL" /run/media/"$USER"/"$LABEL" /mnt/"$LABEL"; do
    if [ -f "$d/brtv-coleta.sh" ]; then MNT=$d; break; fi
  done
  if [ -z "$MNT" ] && [ -n "$DEV" ] && command -v findmnt >/dev/null 2>&1; then
    t=$(findmnt -n -o TARGET -S "$DEV" 2>/dev/null)
    if [ -n "$t" ] && [ -f "$t/brtv-coleta.sh" ]; then MNT=$t; fi
  fi
  [ -n "$MNT" ] && break
  i=$((i+1))
  sleep 1
done

if [ -z "$MNT" ]; then
  echo "BRTV: montagem não apareceu em 30 s (dev=${DEV:-?}) — nada a coletar"
  exit 1
fi

LOG=$MNT/BRTV-AUTO.log
echo "[$(date '+%Y-%m-%d %H:%M:%S')] montagem: $MNT" >> "$LOG"

# 2. já rodou? (evita loop com eventos change do udev)
if [ -f "$MNT/BRTV-PRONTO.txt" ]; then
  echo "BRTV: BRTV-PRONTO.txt já existe em $MNT — apague-o para rodar de novo" | tee -a "$LOG"
  exit 0
fi

# 3. coleta (log no pendrive + espelho no terminal/journal)
echo "[$(date '+%Y-%m-%d %H:%M:%S')] coletando..." >> "$LOG"
sh "$MNT/brtv-coleta.sh" "$MNT" > "$MNT/BRTV-COLETA.out" 2>&1
RC=$?
cat "$MNT/BRTV-COLETA.out" >> "$LOG" 2>/dev/null
tail -40 "$MNT/BRTV-COLETA.out" 2>/dev/null

# 4. sync + BRTV-PRONTO.txt (antes do power-off)
command -v sync >/dev/null 2>&1 && sync
TGZ=$(ls -t "$MNT"/BRTV_BOX_*.tar.gz 2>/dev/null | head -1)
USER_NAME=$(id -un 2>/dev/null || echo "${USER:-?}")
if [ "$RC" = 0 ]; then RESULT=ok; else RESULT="erro (rc=$RC)"; fi
{
  echo "data: $(date '+%Y-%m-%d %H:%M:%S %z')"
  echo "usuario: $USER_NAME"
  echo "resultado: $RESULT"
  echo "tar: ${TGZ:-nenhum}"
  echo "log: $MNT/BRTV-AUTO.log"
} > "$MNT/BRTV-PRONTO.txt" 2>/dev/null
command -v sync >/dev/null 2>&1 && sync

# 5. desliga/ejeta o pendrive (/dev/sdb1 -> /dev/sdb)
BASEDEV=$DEV
case "$DEV" in *[0-9]) BASEDEV=${DEV%[0-9]} ;; esac
if [ -n "$BASEDEV" ]; then
  if command -v udisksctl >/dev/null 2>&1; then
    udisksctl power-off -b "$BASEDEV" >> "$LOG" 2>&1 || udisksctl eject -b "$DEV" >> "$LOG" 2>&1
  elif command -v eject >/dev/null 2>&1; then
    eject "$DEV" >> "$LOG" 2>&1
  else
    echo "falta: udisksctl/eject (pendrive não ejeta sozinho)" >> "$LOG"
  fi
fi
exit $RC

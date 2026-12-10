#!/bin/sh
# preparar.sh — roda no MAC, uma vez, com o pendrive FAT32 encaixado.
# Escreve brtv-coleta.sh e github-token.txt no pendrive.
#   sh preparar.sh                 (acha o pendrive FAT32 em /Volumes)
#   sh preparar.sh /Volumes/MYUSB  (força)
REPO=cfigueiroa/tv-globinho-box
BASE="https://raw.githubusercontent.com/$REPO/main"
DEST="$1"
if [ -z "$DEST" ]; then
  for d in /Volumes/*/; do
    info=$(diskutil info "$d" 2>/dev/null)
    case "$info" in *FAT*|*fat*|*ExFAT*|*exfat*) DEST="$d"; break;; esac
  done
fi
[ -z "$DEST" ] && for d in /Volumes/*/; do [ -w "$d" ] && { DEST="$d"; break; }; done
[ -z "$DEST" ] && { echo "PENDRIVE NÃO ACHADO em /Volumes (encaixe o FAT32)"; exit 1; }
DEST=${DEST%/}; NAME=$(basename "$DEST")
curl -fsSL "$BASE/brtv-coleta.sh" -o "$DEST/brtv-coleta.sh" || cp "$(dirname "$0")/brtv-coleta.sh" "$DEST/brtv-coleta.sh"
chmod +x "$DEST/brtv-coleta.sh"
if command -v gh >/dev/null 2>&1; then gh auth token > "$DEST/github-token.txt" 2>/dev/null && echo "token: ok" || echo "token: vazio (gh auth login)"; else echo "token: gh ausente"; fi
echo ""
echo "PRONTO: $DEST/brtv-coleta.sh"
echo "Na TVBox, um comando só:"
echo "  sh /media/\$USER/$NAME/brtv-coleta.sh        (Ubuntu)"
echo "  sh /storage/XXXX-XXXX/brtv-coleta.sh         (Android, troque XXXX-XXXX)"
echo "Ou sem pendrive de script (Ubuntu): curl -fsSL $BASE/brtv-coleta.sh | sh"

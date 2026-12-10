# Coleta da TVBox (Brasil TV)

`brtv-coleta.sh` roda em **Ubuntu e Android**, direto do pendrive FAT32, sem argumentos.

## O que ele pega (em ordem de valor)

1. `/sdcard/.properties` (e `.config`) — o `key_sn_token` dá a `userToken`, chave 3DES dos 430 blobs do cache (`runtime/scripts/decrypt_all.py <userToken>`).
2. O diretório do app inteiro (`/data/data/com.interactive.brasiliptv` com root; no Ubuntu procura o pacote em qualquer lugar: waydroid, docker, adb).
3. `dumpsys package`, `getprop`, `logcat`, `pm path`, `ip addr`, APKs atuais.
4. `proc/<pid>/maps` do app vivo (para o terceiro dex).

## Como rodar

No Mac (pendrive encaixado):

```
cp ~/repos/tv-globinho/runtime/scripts/box/brtv-coleta.sh /Volumes/<PENDRIVE>/
gh auth token > /Volumes/<PENDRIVE>/github-token.txt
```

Na TVBox:

```
sh /media/$USER/<PENDRIVE>/brtv-coleta.sh        # Ubuntu
sh /storage/XXXX-XXXX/brtv-coleta.sh             # Android
```

Sem token ele para no pendrive. Com token ele sobe sozinho em `github.com/cfigueiroa/tv-globinho-box` (git se houver; senão release via curl).

## Depois

Aviso o Claude (ou: `adb pull` / `git clone`). Ele roda `decrypt_all.py` e fecha os 430 blobs.

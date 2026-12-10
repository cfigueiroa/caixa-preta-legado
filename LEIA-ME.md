# TVBox: coleta em 2 comandos

Repo público mínimo: `github.com/cfigueiroa/tv-globinho-box` (`brtv-coleta.sh`, `preparar.sh`). As rodadas caem em `BRTV_BOX_<data>/` (com `MANIFESTO.txt`, sha256) e nas releases.

**1. No Mac** (pendrive FAT32 encaixado):

```
sh ~/repos/tv-globinho/runtime/scripts/box/preparar.sh
```

Escreve `brtv-coleta.sh` + `github-token.txt` no pendrive e imprime o comando do passo 2.

**2. Na TVBox** (pendrive encaixado, um comando):

```
sh /media/$USER/<PENDRIVE>/brtv-coleta.sh
```

Ubuntu sem pendrive de script: `curl -fsSL https://raw.githubusercontent.com/cfigueiroa/tv-globinho-box/main/brtv-coleta.sh | sh`.

O script acha o pendrive sozinho, tenta root, pega `/sdcard/.properties` (`key_sn_token` → `userToken` → 430 blobs), a pasta inteira do app (`/data/data/...` com root; no Ubuntu procura o pacote em waydroid/docker/adb), `dumpsys`/`getprop`/`logcat`/`pm path`/APKs/`proc/<pid>/maps`, grava `MANIFESTO.txt` + `.tar.gz` no pendrive e **sobe no repo público** quando há token. Sem token, fica no pendrive.

**3.** O Claude puxa (`git clone`, público) e roda `decrypt_all.py`.

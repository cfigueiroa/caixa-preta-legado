# tv-globinho-box

Repo público mínimo da coleta da TVBox (Brasil TV). Cada rodada é a pasta `BRTV_BOX_<data>/` (com `MANIFESTO.txt`, sha256) e o `.tar.gz` nas releases.

```
# 1. no Mac, com o pendrive FAT32 encaixado
sh ~/repos/tv-globinho/runtime/scripts/box/preparar.sh

# 2. na TVBox, com o pendrive encaixado
sh /media/$USER/<PENDRIVE>/brtv-coleta.sh
```

`brtv-coleta.sh` roda em Ubuntu e Android, acha o pendrive sozinho, coleta os segredos (`/sdcard/.properties` → `key_sn_token` → `userToken`), a pasta do app, estado do sistema e APKs, e sobe aqui quando há token (`github-token.txt` no pendrive). Detalhes em `LEIA-ME.md`.

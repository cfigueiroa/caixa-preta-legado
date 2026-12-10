# tv-globinho-box

Repo público mínimo da coleta da TVBox (Brasil TV). Cada rodada é a pasta `BRTV_BOX_<data>/`
(com `MANIFESTO.txt`, sha256) e o `.tar.gz`; com token, sobe aqui. Detalhes em `LEIA-ME.md`.

```
# 1. no Mac, com o pendrive FAT32 encaixado
sh ~/repos/tv-globinho/runtime/scripts/box/preparar.sh

# 2. na TVBox (Ubuntu), com o pendrive encaixado — uma vez só
sh /media/$USER/BRTV/brtv-coleta.sh --instalar

# 2. na TVBox — coleta agora
sh /media/$USER/BRTV/brtv-coleta.sh
```

**Modo automático:** depois do `--instalar`, plugou o `BRTV` = coleta sozinha (udev +
`/usr/local/lib/brtv/auto.sh`). Espere o `BRTV-PRONTO.txt` na raiz do pendrive: data, usuário,
resultado e caminho do tar.gz. Para rodar de novo: apague `BRTV-PRONTO.txt` e replugue.

Sem `--instalar`/sudo/udev: `sh /media/$USER/BRTV/brtv-auto.sh` na mão faz o mesmo (espera a
montagem, coleta, grava o `BRTV-PRONTO.txt` e ejeta). Android:
`sh /storage/XXXX-XXXX/brtv-coleta.sh`. Sem pendrive de script:
`curl -fsSL https://raw.githubusercontent.com/cfigueiroa/tv-globinho-box/main/brtv-coleta.sh | sh`.

`brtv-coleta.sh` roda em Ubuntu e Android (`/bin/sh`, toybox): acha o pendrive sozinho, coleta os
segredos (`.properties` → `key_sn_token` → `userToken`), a pasta do app, `dumpsys`/`getprop`/
`logcat`/`pm path`/APKs, grava `MANIFESTO.txt` + `.tar.gz` e sobe aqui quando há token
(`github-token.txt` no pendrive). Tudo que faltar vira linha `falta:` no `00-log.txt` e no
resumo final — nada aborta a coleta. Opções: `--no-push`, `--token=X`, `--frida`, `--heap`.

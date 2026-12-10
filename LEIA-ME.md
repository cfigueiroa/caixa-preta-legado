# TVBox: a coleta roda sozinha ao plugar

Repo público mínimo: `github.com/cfigueiroa/tv-globinho-box` (`brtv-coleta.sh`, `brtv-auto.sh`,
`brtv-udev.rules`, `preparar.sh`). Cada rodada cai em `BRTV_BOX_<data>/` (com `MANIFESTO.txt`,
sha256) e no `.tar.gz`; com token, sobe no repo.

## 1. No Mac (pendrive FAT32 encaixado)

```
sh ~/repos/tv-globinho/runtime/scripts/box/preparar.sh
```

`preparar.sh` renomeia o volume para `BRTV` (`diskutil rename`; se falhar, avisa e segue), grava
`brtv-coleta.sh`, `brtv-auto.sh`, `brtv-udev.rules` e `github-token.txt` (`gh auth token`) no
pendrive e imprime os dois comandos do passo 2.

## 2. Na TVBox (pendrive encaixado)

```
# uma vez só: liga o modo automático (copia auto.sh p/ /usr/local/lib/brtv,
# grava /etc/udev/rules.d/99-brtv.rules e recarrega o udev; usa sudo se houver)
sh /media/$USER/BRTV/brtv-coleta.sh --instalar

# coleta agora
sh /media/$USER/BRTV/brtv-coleta.sh
```

Sem `--instalar`/sudo/udev: rode `sh /media/$USER/BRTV/brtv-auto.sh` na mão — ele espera até 30 s
a montagem, coleta, grava `BRTV-PRONTO.txt` e tenta ejeta o pendrive.

## Modo automático

Depois do `--instalar`: **plugou o BRTV = coleta sozinha** (udev casa `ENV{ID_FS_LABEL}=="BRTV"`
e dispara `/usr/local/lib/brtv/auto.sh`). Espere o `BRTV-PRONTO.txt` na raiz do pendrive: data,
usuário, resultado e caminho do tar.gz. Para rodar de novo: apague `BRTV-PRONTO.txt` e replugue.

## O que a coleta pega

- Segredos: `.properties`/`.config` (`key_sn_token` → `userToken` → 430 blobs); no Ubuntu, também
  `$HOME` e o `sdcard/` que estiver no pendrive.
- App (`com.interactive.brasiliptv`, `com.swl.classichtvmarket`): `Android/data`, `obb`,
  `/data/data` (com root); no Ubuntu procura em `/home /var /data /mnt /opt /usr/lib/android*`
  (`-maxdepth 8`, 5 resultados) e nos dispositivos `adb`.
- Sistema: `getprop`, `dumpsys package`, `logcat -b all` (fallback `logcat -d`), `settings list`,
  `pm path`, rede (`ip addr` → `ifconfig` → `netcfg` → `/proc/net`), `uname`, os-release, `df`,
  `free` (fallback `/proc/meminfo`), `ps`, `docker ps` (se houver), `adb version`.
- APKs do app, `MANIFESTO.txt` (sha256sum → shasum → md5sum) e `BRTV_BOX_<data>.tar.gz`.
- Opções: `--no-push`, `--token=X`, `--frida` (avisa se não há frida-server/frida-ps),
  `--heap` (root para `/proc/<pid>/smaps`; sem root avisa e segue), `/caminho` do pendrive.
- Robustez: shebang `/bin/sh` (dash/toybox), todo comando externo passa por `command -v` e o que
  faltar vira linha `falta:` no `00-log.txt` e no resumo final — nada aborta a coleta.

## 3. Depois

O Claude puxa (`git clone`, público) e roda `decrypt_all.py`.

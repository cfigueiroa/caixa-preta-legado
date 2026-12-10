# tv-globinho-box

Evidências coletadas na TVBox (Brasil TV) pela perícia. Cada rodada é a pasta `BRTV_BOX_<data>/` (com `MANIFESTO.txt`, sha256) e o `.tar.gz` nas releases.

## Como usar

No Mac, com o pendrive FAT32 encaixado:

```
cp ~/repos/tv-globinho/runtime/scripts/box/brtv-coleta.sh /Volumes/<PENDRIVE>/
gh auth token > /Volumes/<PENDRIVE>/github-token.txt
```

Na TVBox:

```
sh /media/$USER/<PENDRIVE>/brtv-coleta.sh        # Ubuntu
sh /storage/XXXX-XXXX/brtv-coleta.sh             # Android
```

Sem token ele para no pendrive; com token sobe aqui sozinho. O que ele pega está em `LEIA-ME.md`. Script-fonte: `runtime/scripts/box/brtv-coleta.sh` no repo `tv-globinho`.

#!/bin/sh
# A prova do repositório, a mesma que o workflow Entrar roda antes de mesclar uma PR. Só lê: não muda nada.
#   sh ferramentas/checar.sh
# Sintaxe do JS, do sh e do Python, os JSONs, a versão (modulos.json = topo do CHANGELOG.md) e os testes: os do Estúdio
# (generativo/*.test.mjs, sem Chrome, rede nem bibliotecas baixadas) e os do contrato (tests/, com uma instalação de verdade numa porta livre, nunca a 8869).
RAIZ=$(cd "$(dirname "$0")/.." && pwd); cd "$RAIZ"; export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"; ERROS=0
ID=video-generativo
for f in ferramentas/*.mjs tests/*.mjs generativo/*.mjs generativo/ui/app.js generativo/base/*.js generativo/exemplos/*.js; do
  [ -f "$f" ] || continue; node --check "$f" 2>/dev/null && echo "ok   js    $f" || { echo "ERRO js    $f"; ERROS=$((ERROS+1)); }; done
for f in modulo-generativo/*.sh ferramentas/*.sh; do
  [ -f "$f" ] || continue; sh -n "$f" 2>/dev/null && echo "ok   sh    $f" || { echo "ERRO sh    $f"; ERROS=$((ERROS+1)); }; done
if command -v python3 >/dev/null 2>&1; then for f in ; do
  [ -f "$f" ] || continue; python3 -c "import ast,sys; ast.parse(open(sys.argv[1], encoding='utf-8').read())" "$f" 2>/dev/null && echo "ok   py    $f" || { echo "ERRO py    $f"; ERROS=$((ERROS+1)); }; done
else echo "aviso sem python3: a sintaxe do Python não foi conferida"; fi
for f in modulos.json config.json ; do
  [ -f "$f" ] || continue; node -e "JSON.parse(require('fs').readFileSync('$f','utf8'))" 2>/dev/null && echo "ok   json  $f" || { echo "ERRO json  $f"; ERROS=$((ERROS+1)); }; done
N=$(node -e "console.log(require('$RAIZ/modulos.json').modulos.length)" 2>/dev/null)
[ "$N" = "1" ] && echo "ok   modulos.json com um módulo só" || { echo "ERRO modulos.json tem ${N:-?} módulos (o importar pelo link exige um)"; ERROS=$((ERROS+1)); }
V=$(node -e "console.log(require('$RAIZ/modulos.json').modulos[0].versao)" 2>/dev/null)
C=$(sed -n 's/^## \([0-9][0-9.]*\).*/\1/p' CHANGELOG.md 2>/dev/null | head -1)
[ -n "$V" ] && [ "$V" = "$C" ] && echo "ok   versão $ID $V no modulos.json e no CHANGELOG.md" || { echo "ERRO versão: modulos.json diz ${V:-nada} e o CHANGELOG.md diz ${C:-nada}"; ERROS=$((ERROS+1)); }
git rev-parse -q --verify "refs/tags/$ID-v$V" >/dev/null 2>&1 && echo "ok   marca $ID-v$V no git" || echo "aviso falta a marca $ID-v$V no git (o workflow Entrar cria ao mesclar)"
L=$(mktemp); if node --test generativo/*.test.mjs tests/*.test.mjs >"$L" 2>&1; then echo "ok   testes ($(sed -n 's/^. pass //p' "$L") passaram)"; else tail -n 40 "$L"; echo "ERRO testes"; ERROS=$((ERROS+1)); fi
rm -f "$L"
echo "erros: $ERROS"; [ $ERROS -eq 0 ]

#!/usr/bin/env bash
# Puente web → Claude Code. Lo lanza /scan-living escucha en segundo plano (no gasta tokens mientras espera).
# Late cada 5 s en .claude/puente/escucha.json (la web lo usa para mostrar «Claude conectado»)
# y termina en cuanto la web deja .claude/puente/peticion.json: eso despierta a la sesión de Claude.
cd "$(dirname "$0")/../.." || exit 1
D=.claude/puente
mkdir -p "$D"
trap 'rm -f "$D/escucha.json"' EXIT
while [ ! -f "$D/peticion.json" ]; do
  printf '{"pid":%s,"latido":"%s"}' "$$" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$D/escucha.json.tmp" && mv "$D/escucha.json.tmp" "$D/escucha.json"
  sleep 5
done
echo "PETICION DE ESCANEO DESDE LA WEB:"
cat "$D/peticion.json"

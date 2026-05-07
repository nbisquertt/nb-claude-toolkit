#!/bin/bash
# Hook PreToolUse:Bash — bloquea comandos destructivos
INPUT=$(cat)
COMMAND=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tool_input',{}).get('command',''))" 2>/dev/null)

# Bloquear rm -rf
if echo "$COMMAND" | grep -qE 'rm\s+-rf'; then
  echo "BLOQUEADO: rm -rf no permitido. Borra archivos específicos en lugar de directorios completos." >&2
  exit 2
fi

# Bloquear acceso a DB de producción
if echo "$COMMAND" | grep -qiE '(production|prod).*(psql|pg_dump|DATABASE_URL)'; then
  echo "BLOQUEADO: acceso directo a base de datos de producción." >&2
  exit 2
fi

# Bloquear exfiltración de red (excepto localhost)
if echo "$COMMAND" | grep -qE 'curl\s+https://' ; then
  echo "BLOQUEADO: curl a URLs externas no permitido." >&2
  exit 2
fi

if echo "$COMMAND" | grep -qE '(wget|nc\s|netcat)\s'; then
  echo "BLOQUEADO: comandos de red no permitidos." >&2
  exit 2
fi

# Bloquear lectura de secrets via bash
if echo "$COMMAND" | grep -qE '(cat|less|head|tail|more)\s+.*\.(env|pem|key|cert)'; then
  echo "BLOQUEADO: no leer archivos de secrets via bash." >&2
  exit 2
fi

exit 0

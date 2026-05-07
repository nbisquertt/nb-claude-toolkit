#!/bin/bash
# Hook PreToolUse:Read — bloquea lectura de archivos de secrets
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tool_input',{}).get('file_path',''))" 2>/dev/null)

if [[ -z "$FILE_PATH" ]]; then exit 0; fi

# Bloquear .env y variantes
if echo "$FILE_PATH" | grep -qE '\.env(\.|$)'; then
  echo "BLOQUEADO: lectura de archivos .env no permitida." >&2
  exit 2
fi

# Bloquear secrets/credentials
if echo "$FILE_PATH" | grep -qE '(secrets?/|credentials?|\.pem|\.key|\.cert)'; then
  echo "BLOQUEADO: lectura de archivos de credenciales no permitida." >&2
  exit 2
fi

exit 0

#!/bin/bash
# Hook PreToolUse:Edit|Write|MultiEdit: registra archivo tocado y avisa
# a Claude si otra sesion lo toco recientemente.

source "${CLAUDE_PLUGIN_ROOT:-$CLAUDE_PROJECT_DIR/.claude}/hooks/coord-common.sh"

INPUT=$(cat)
FILE=$(echo "$INPUT" | python3 -c "import sys,json
try:
  d=json.load(sys.stdin)
  ti=d.get('tool_input',{})
  print(ti.get('file_path') or ti.get('path') or '')
except Exception:
  print('')" 2>/dev/null)

[ -z "$FILE" ] && exit 0

MY_FILE=$(session_file)
NOW=$(iso_now)

# Si mi archivo no existe (no se ejecuto SessionStart por algun motivo), crearlo silente.
if [ ! -f "$MY_FILE" ]; then
  SESSION_ID=$(get_session_id)
  cat > "$MY_FILE" <<EOF
## Sesion ${SESSION_ID}

- Iniciada: ${NOW}
- Ultima actividad: ${NOW}
- Archivos tocados:
EOF
fi

# Append archivo tocado.
echo "  - ${NOW} ${FILE}" >> "$MY_FILE"
# Update last activity (rebuild ultima actividad line).
TMP="$MY_FILE.tmp"
awk -v now="$NOW" '
  /^- Ultima actividad:/ { print "- Ultima actividad: " now; next }
  { print }
' "$MY_FILE" > "$TMP" && mv "$TMP" "$MY_FILE"

# Verificar si otra sesion toco este mismo archivo en los ultimos 10 min.
TEN_MIN_AGO=$(date -u -v-10M +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || date -u -d '10 minutes ago' +%Y-%m-%dT%H:%M:%SZ 2>/dev/null)

CONFLICTOS=()
for f in "$COORD_DIR"/session-*.md; do
  [ -f "$f" ] || continue
  [ "$f" = "$MY_FILE" ] && continue
  # Buscar lineas que contengan el archivo y fecha posterior a TEN_MIN_AGO.
  while IFS= read -r line; do
    LINE_TS=$(echo "$line" | awk '{print $2}')
    LINE_FILE=$(echo "$line" | awk '{print $3}')
    if [ "$LINE_FILE" = "$FILE" ]; then
      if [ -n "$TEN_MIN_AGO" ] && [ "$LINE_TS" \> "$TEN_MIN_AGO" ]; then
        OTHER_SESSION=$(basename "$f" .md | sed 's/^session-//')
        CONFLICTOS+=("La sesion ${OTHER_SESSION} toco ${FILE} a las ${LINE_TS}")
      fi
    fi
  done < <(grep -E '^\s*-\s+[0-9]' "$f" 2>/dev/null)
done

if [ ${#CONFLICTOS[@]} -gt 0 ]; then
  echo "ATENCION COORDINACION ENTRE VENTANAS:" >&2
  for c in "${CONFLICTOS[@]}"; do
    echo "  - $c" >&2
  done
  echo "Verifica si la otra ventana sigue trabajando en ese archivo antes de continuar." >&2
fi

exit 0

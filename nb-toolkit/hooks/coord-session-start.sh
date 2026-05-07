#!/bin/bash
# Hook SessionStart: registra esta sesion y muestra que estan haciendo las otras.
# Lo que se imprima a stdout es inyectado al contexto de Claude.

source "${CLAUDE_PLUGIN_ROOT:-$CLAUDE_PROJECT_DIR/.claude}/hooks/coord-common.sh"

cleanup_stale

MY_FILE=$(session_file)
SESSION_ID=$(get_session_id)
NOW=$(iso_now)

# Crear archivo de mi sesion.
cat > "$MY_FILE" <<EOF
## Sesion ${SESSION_ID}

- Iniciada: ${NOW}
- Ultima actividad: ${NOW}
- Archivos tocados:
EOF

# Mostrar otras sesiones activas a Claude.
OTHERS=$(list_other_sessions 2>/dev/null)

if [ -n "$OTHERS" ]; then
  cat <<EOF
=== COORDINACION ENTRE VENTANAS DE CLAUDE CODE ===
Hay otras sesiones activas en este repositorio. Antes de tocar archivos,
considera si pueden estar siendo modificados en otra ventana.

$OTHERS
==================================================
EOF
fi

exit 0

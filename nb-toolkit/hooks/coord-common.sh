#!/bin/bash
# Funciones comunes para los hooks de coordinacion entre ventanas Claude Code.

COORD_DIR="$CLAUDE_PROJECT_DIR/.claude/coordination/active"
mkdir -p "$COORD_DIR"

# Identificador estable por ventana (terminal TTY).
# Misma ventana = misma sesion = mismo archivo.
get_session_id() {
  if [ -n "$CLAUDE_SESSION_ID" ]; then
    echo "$CLAUDE_SESSION_ID" | tr -c 'a-zA-Z0-9' '-' | head -c 16
    return
  fi
  # TTY identifica la ventana. md5sum tiene flavors distintos en mac/linux.
  local tty_id
  tty_id=$(tty 2>/dev/null || echo "no-tty-$$")
  if command -v md5 >/dev/null 2>&1; then
    echo "$tty_id" | md5 | head -c 8
  elif command -v md5sum >/dev/null 2>&1; then
    echo "$tty_id" | md5sum | head -c 8
  else
    echo "$tty_id" | tr -c 'a-zA-Z0-9' '-' | tail -c 8
  fi
}

session_file() {
  echo "$COORD_DIR/session-$(get_session_id).md"
}

# Limpia archivos de sesion abandonados (>2h sin actividad).
cleanup_stale() {
  find "$COORD_DIR" -type f -name 'session-*.md' -mmin +120 -delete 2>/dev/null
}

# Lista las otras sesiones activas. Imprime su contenido.
list_other_sessions() {
  local mine
  mine=$(session_file)
  local found=0
  for f in "$COORD_DIR"/session-*.md; do
    [ -f "$f" ] || continue
    [ "$f" = "$mine" ] && continue
    found=1
    cat "$f"
    echo ""
  done
  return $found
}

iso_now() {
  date -u +%Y-%m-%dT%H:%M:%SZ
}

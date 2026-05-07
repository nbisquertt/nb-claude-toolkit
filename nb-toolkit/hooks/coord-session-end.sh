#!/bin/bash
# Hook Stop: marca esta sesion como terminada borrando su archivo.

source "${CLAUDE_PLUGIN_ROOT:-$CLAUDE_PROJECT_DIR/.claude}/hooks/coord-common.sh"

MY_FILE=$(session_file)
[ -f "$MY_FILE" ] && rm -f "$MY_FILE"

exit 0

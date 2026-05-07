# nb-claude-toolkit

Marketplace personal de plugins de Claude Code para proyectos TypeScript/Next.js/Prisma.

## Qué incluye

### Plugin `nb-toolkit`

**17 agents** (subagentes especializados que Claude puede invocar):

- **Generales**: `code-explorer`, `git-helper`, `project-manager-senior`
- **Backend / arquitectura**: `backend-architect`, `database-optimizer`, `engineering-database-optimizer`, `prisma-expert`
- **Frontend**: `nextjs-expert`
- **TypeScript**: `typescript-pro`, `typescript-expert`
- **Calidad**: `engineering-code-reviewer`, `tdd-orchestrator`, `testing-accessibility-auditor`, `testing-evidence-collector`, `testing-performance-benchmarker`, `testing-reality-checker`
- **Seguridad / perf / deploy**: `engineering-security-engineer`, `performance-engineer`, `deployment-engineer`

**6 hooks** (corren automáticamente):

- `block-dangerous.sh` — bloquea `rm -rf`, acceso a DB de prod, exfiltración por curl/wget
- `protect-secrets.sh` — bloquea lectura de `.env`, `.pem`, `.key`, `.cert`
- `coord-session-start.sh` / `coord-edit.sh` / `coord-session-end.sh` — coordinación entre múltiples ventanas de Claude Code en el mismo repo (te avisa si otra sesión tocó el mismo archivo)

## Instalación

### Una sola vez (desde cualquier proyecto)

```bash
# Agregar este marketplace a tu Claude Code
/plugin marketplace add nbisquertt/nb-claude-toolkit
```

### En cada proyecto donde quieras usarlo

```bash
/plugin install nb-toolkit@nb-claude-toolkit
```

Listo. Los agents quedan disponibles vía Task tool y los hooks corren automáticamente.

## Verificar que funciona

```bash
/plugin list
```

Deberías ver `nb-toolkit` activo.

## Actualizar

```bash
/plugin marketplace update nb-claude-toolkit
/plugin update nb-toolkit
```

## Estructura

```
nb-claude-toolkit/
├── .claude-plugin/
│   └── marketplace.json
├── nb-toolkit/
│   ├── .claude-plugin/
│   │   └── plugin.json
│   ├── agents/         (17 *.md)
│   └── hooks/
│       ├── hooks.json
│       └── *.sh
└── README.md
```

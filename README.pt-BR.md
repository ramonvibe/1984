# Documentação em português brasileiro

O README principal agora está em português. Consulte [README.md](README.md) para instalação, desenvolvimento e configuração.

## Exportar dados

`make export` gera `export-1984.json` com todos os workspaces, usuários, projetos, releases, sprints, issues, labels, subtarefas, comentários, registros de tempo, vínculos do GitHub e atividades (sem senhas nem tokens). Formato: `scripts/EXPORT-FORMAT.md`. Sem Docker: `psql "$DATABASE_URL" -XAt -f scripts/export.sql > export-1984.json`.

Formato de exportação do 1984 (JSON, um documento só). Datas em ISO 8601 (timestamptz como vem do Postgres em to_json), campos date como "YYYY-MM-DD". Ids são os ids originais do 1984.

{
  "format": "1984-export",
  "version": 1,
  "exported_at": "...",
  "workspaces": [{
    "id", "name", "app_name", "sprints_are_releases", "created_at",
    "users": [{ "id", "name", "email", "role", "active", "created_at", "avatar_base64" (ou null), "avatar_content_type" (ou null) }],
    "labels": [{ "id", "name", "color" }],
    "activity": [ eventos com issue_id null deste workspace: { "actor_id", "project_id", "kind", "data", "created_at" } ],
    "projects": [{
      "id", "key", "name", "description", "status", "created_at", "updated_at",
      "members": [user_id, ...],
      "releases": [{ "id", "version", "name", "description", "changelog", "status", "target_date", "published_at", "github_tag", "github_url", "created_at", "updated_at" }],
      "sprints": [{ "id", "name", "start_date", "end_date", "started_at", "created_at" }],
      "issues": [{
        "id", "number", "title", "description", "type", "status", "priority",
        "assignee_id", "reporter_id", "estimated_minutes", "start_date", "due_date",
        "release_id", "sprint_id", "created_at", "updated_at", "closed_at",
        "labels": ["nome", ...],
        "subtasks": [{ "title", "completed", "created_at", "updated_at" }],
        "comments": [{ "user_id", "body", "created_at", "updated_at" }],
        "time_entries": [{ "user_id", "started_at", "ended_at", "duration_seconds", "description", "created_at" }],
        "commits": [{ "sha", "message", "url", "author_name", "authored_at" }],
        "pull_requests": [{ "number", "title", "state", "merged", "url", "created_at", "updated_at" }],
        "activity": [{ "actor_id", "kind", "data", "created_at" }]   // data é o jsonb original; issue.status_changed tem {"from","to"}
      }]
    }]
  }]
}
Listas vazias saem como [] (nunca null). Ordenar por created_at/id.
Valores 1984: type bug|feature|improvement|task; status backlog|todo|in_progress|review|done|canceled; priority low|medium|high|urgent; release status planning|active|released|canceled.

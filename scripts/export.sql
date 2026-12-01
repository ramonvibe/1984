-- Full data export as one JSON document (format: scripts/EXPORT-FORMAT.md).
-- Leaves out secrets: password hashes, sessions, invites, GitHub installations.
--   make export   (or: psql "$DATABASE_URL" -XAt -f scripts/export.sql > export-1984.json)
SELECT json_build_object(
  'format', '1984-export',
  'version', 1,
  'exported_at', now(),
  'workspaces', coalesce((
    SELECT json_agg(json_build_object(
      'id', w.id, 'name', w.name, 'app_name', w.app_name,
      'sprints_are_releases', w.sprints_are_releases, 'created_at', w.created_at,
      'users', coalesce((
        SELECT json_agg(json_build_object(
          'id', u.id, 'name', u.name, 'email', u.email, 'role', u.role, 'active', u.active,
          'created_at', u.created_at,
          'avatar_base64', replace(encode(u.avatar, 'base64'), E'\n', ''),
          'avatar_content_type', u.avatar_content_type
        ) ORDER BY u.id) FROM users u WHERE u.workspace_id = w.id), '[]'),
      'labels', coalesce((
        SELECT json_agg(json_build_object('id', l.id, 'name', l.name, 'color', l.color) ORDER BY l.id)
        FROM labels l WHERE l.workspace_id = w.id), '[]'),
      'activity', coalesce((
        SELECT json_agg(json_build_object(
          'actor_id', a.actor_id, 'project_id', a.project_id, 'kind', a.kind, 'data', a.data, 'created_at', a.created_at
        ) ORDER BY a.created_at, a.id) FROM activity_events a WHERE a.workspace_id = w.id AND a.issue_id IS NULL), '[]'),
      'projects', coalesce((
        SELECT json_agg(json_build_object(
          'id', p.id, 'key', p.key, 'name', p.name, 'description', p.description, 'status', p.status,
          'created_at', p.created_at, 'updated_at', p.updated_at,
          'members', coalesce((SELECT json_agg(pm.user_id ORDER BY pm.user_id) FROM project_members pm WHERE pm.project_id = p.id), '[]'),
          'releases', coalesce((
            SELECT json_agg(json_build_object(
              'id', r.id, 'version', r.version, 'name', r.name, 'description', r.description, 'changelog', r.changelog,
              'status', r.status, 'target_date', r.target_date, 'published_at', r.published_at,
              'github_tag', r.github_tag, 'github_url', r.github_url, 'created_at', r.created_at, 'updated_at', r.updated_at
            ) ORDER BY r.created_at, r.id) FROM releases r WHERE r.project_id = p.id), '[]'),
          'sprints', coalesce((
            SELECT json_agg(json_build_object(
              'id', s.id, 'name', s.name, 'start_date', s.start_date, 'end_date', s.end_date,
              'started_at', s.started_at, 'created_at', s.created_at
            ) ORDER BY s.start_date, s.id) FROM sprints s WHERE s.project_id = p.id), '[]'),
          'issues', coalesce((
            SELECT json_agg(json_build_object(
              'id', i.id, 'number', i.number, 'title', i.title, 'description', i.description,
              'type', i.type, 'status', i.status, 'priority', i.priority,
              'assignee_id', i.assignee_id, 'reporter_id', i.reporter_id, 'estimated_minutes', i.estimated_minutes,
              'start_date', i.start_date, 'due_date', i.due_date, 'release_id', i.release_id, 'sprint_id', i.sprint_id,
              'created_at', i.created_at, 'updated_at', i.updated_at, 'closed_at', i.closed_at,
              'labels', coalesce((SELECT json_agg(l.name ORDER BY l.name) FROM issue_labels il JOIN labels l ON l.id = il.label_id WHERE il.issue_id = i.id), '[]'),
              'subtasks', coalesce((
                SELECT json_agg(json_build_object('title', st.title, 'completed', st.completed, 'created_at', st.created_at, 'updated_at', st.updated_at) ORDER BY st.created_at, st.id)
                FROM issue_subtasks st WHERE st.issue_id = i.id), '[]'),
              'comments', coalesce((
                SELECT json_agg(json_build_object('user_id', c.user_id, 'body', c.body, 'created_at', c.created_at, 'updated_at', c.updated_at) ORDER BY c.created_at, c.id)
                FROM comments c WHERE c.issue_id = i.id), '[]'),
              'time_entries', coalesce((
                SELECT json_agg(json_build_object('user_id', t.user_id, 'started_at', t.started_at, 'ended_at', t.ended_at,
                  'duration_seconds', t.duration_seconds, 'description', t.description, 'created_at', t.created_at) ORDER BY t.started_at, t.id)
                FROM time_entries t WHERE t.issue_id = i.id), '[]'),
              'commits', coalesce((
                SELECT json_agg(json_build_object('sha', gc.sha, 'message', gc.message, 'url', gc.url, 'author_name', gc.author_name, 'authored_at', gc.authored_at) ORDER BY gc.authored_at, gc.id)
                FROM github_commits gc WHERE gc.issue_id = i.id), '[]'),
              'pull_requests', coalesce((
                SELECT json_agg(json_build_object('number', pr.number, 'title', pr.title, 'state', pr.state, 'merged', pr.merged, 'url', pr.url, 'created_at', pr.created_at, 'updated_at', pr.updated_at) ORDER BY pr.created_at, pr.id)
                FROM github_pull_requests pr WHERE pr.issue_id = i.id), '[]'),
              'activity', coalesce((
                SELECT json_agg(json_build_object('actor_id', a.actor_id, 'kind', a.kind, 'data', a.data, 'created_at', a.created_at) ORDER BY a.created_at, a.id)
                FROM activity_events a WHERE a.issue_id = i.id), '[]')
            ) ORDER BY i.number) FROM issues i WHERE i.project_id = p.id), '[]')
        ) ORDER BY p.id) FROM projects p WHERE p.workspace_id = w.id), '[]')
    ) ORDER BY w.id) FROM workspaces w), '[]')
);

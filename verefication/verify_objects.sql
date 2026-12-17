SELECT 'View' AS object_type, viewname AS object_name
FROM pg_views
WHERE schemaname = 'public'

UNION ALL

SELECT 'Function', p.proname
FROM pg_proc p
JOIN pg_namespace n ON p.pronamespace = n.oid
WHERE n.nspname = 'public'

UNION ALL

SELECT 'Trigger', trigger_name
FROM information_schema.triggers
WHERE trigger_schema = 'public'

ORDER BY object_type, object_name;
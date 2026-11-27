SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'clinica'
ORDER BY table_name;

SELECT table_name, constraint_name, constraint_type
FROM information_schema.table_constraints
WHERE table_schema = 'clinica'
  AND constraint_type IN ('PRIMARY KEY', 'FOREIGN KEY', 'UNIQUE', 'CHECK')
  AND constraint_name NOT LIKE '%not_null%'
ORDER BY table_name, constraint_type;

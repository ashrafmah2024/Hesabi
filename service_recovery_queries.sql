-- SQL Queries for Service Recovery and Debugging

-- 1. Find all operations with null service
SELECT 
    id,
    operation_name,
    client_name,
    service,
    service_id,
    created_at,
    status
FROM operations 
WHERE service IS NULL 
   OR service_id IS NULL
ORDER BY created_at DESC;

-- 2. Find operations that might need service assignment based on operation name patterns
SELECT 
    id,
    operation_name,
    client_name,
    CASE 
        WHEN operation_name LIKE '%UV%' THEN 'UV Printing'
        WHEN operation_name LIKE '%Digital%' THEN 'Digital Printing'
        WHEN operation_name LIKE '%Offset%' THEN 'Offset Printing'
        WHEN operation_name LIKE '%Test%' THEN 'Testing Service'
        ELSE 'Unknown Service'
    END as suggested_service
FROM operations 
WHERE service IS NULL 
   OR service_id IS NULL;

-- 3. Update operations with null service based on operation name patterns
-- (Run these one by one and verify results)

-- For UV operations
UPDATE operations 
SET service_id = (SELECT id FROM services WHERE name LIKE '%UV%' LIMIT 1)
WHERE (service IS NULL OR service_id IS NULL) 
  AND operation_name LIKE '%UV%'
  AND EXISTS (SELECT 1 FROM services WHERE name LIKE '%UV%');

-- For Digital operations  
UPDATE operations 
SET service_id = (SELECT id FROM services WHERE name LIKE '%Digital%' LIMIT 1)
WHERE (service IS NULL OR service_id IS NULL) 
  AND operation_name LIKE '%Digital%'
  AND EXISTS (SELECT 1 FROM services WHERE name LIKE '%Digital%');

-- For Test operations (use a default testing service)
UPDATE operations 
SET service_id = (SELECT id FROM services WHERE name LIKE '%Test%' OR name LIKE '%Default%' LIMIT 1)
WHERE (service IS NULL OR service_id IS NULL) 
  AND operation_name LIKE '%Test%'
  AND EXISTS (SELECT 1 FROM services WHERE name LIKE '%Test%' OR name LIKE '%Default%');

-- 4. Check available services to understand what options exist
SELECT 
    id,
    name,
    description,
    is_active,
    created_at
FROM services 
WHERE is_active = true
ORDER BY name;

-- 5. Find the most commonly used service (for fallback)
SELECT 
    s.id,
    s.name,
    COUNT(o.id) as usage_count
FROM services s
LEFT JOIN operations o ON o.service_id = s.id
WHERE s.is_active = true
GROUP BY s.id, s.name
ORDER BY usage_count DESC
LIMIT 5;

-- 6. Verification query after fixes
SELECT 
    COUNT(*) as total_operations,
    COUNT(service_id) as operations_with_service,
    COUNT(*) - COUNT(service_id) as operations_without_service
FROM operations;
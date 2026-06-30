-- ============================================
-- База данных: Organization
-- ============================================

-- ============================================
-- Задача 1
-- Все подчинённые Ивана Иванова (рекурсивно) с проектами и задачами
-- ============================================

WITH RECURSIVE subordinates AS (
    SELECT EmployeeID, Name, ManagerID, DepartmentID, RoleID
    FROM Employees
    WHERE EmployeeID = 1

    UNION ALL

    SELECT e.EmployeeID, e.Name, e.ManagerID, e.DepartmentID, e.RoleID
    FROM Employees e
    JOIN subordinates s ON e.ManagerID = s.EmployeeID
)
SELECT s.EmployeeID, s.Name AS EmployeeName, s.ManagerID,
       d.DepartmentName, r.RoleName,
       STRING_AGG(DISTINCT p.ProjectName, ', ') AS ProjectNames,
       STRING_AGG(DISTINCT t.TaskName, ', ') AS TaskNames
FROM subordinates s
JOIN Departments d ON s.DepartmentID = d.DepartmentID
JOIN Roles r ON s.RoleID = r.RoleID
LEFT JOIN Projects p ON p.DepartmentID = s.DepartmentID
LEFT JOIN Tasks t ON t.AssignedTo = s.EmployeeID
GROUP BY s.EmployeeID, s.Name, s.ManagerID, d.DepartmentName, r.RoleName
ORDER BY s.Name;


-- ============================================
-- Задача 2
-- То же самое + количество задач и количество прямых подчинённых
-- ============================================

WITH RECURSIVE subordinates AS (
    SELECT EmployeeID, Name, ManagerID, DepartmentID, RoleID
    FROM Employees
    WHERE EmployeeID = 1

    UNION ALL

    SELECT e.EmployeeID, e.Name, e.ManagerID, e.DepartmentID, e.RoleID
    FROM Employees e
    JOIN subordinates s ON e.ManagerID = s.EmployeeID
),
direct_count AS (
    SELECT ManagerID, COUNT(*) AS cnt
    FROM Employees
    WHERE ManagerID IS NOT NULL
    GROUP BY ManagerID
)
SELECT s.EmployeeID, s.Name AS EmployeeName, s.ManagerID,
       d.DepartmentName, r.RoleName,
       STRING_AGG(DISTINCT p.ProjectName, ', ') AS ProjectNames,
       STRING_AGG(DISTINCT t.TaskName, ', ') AS TaskNames,
       COUNT(DISTINCT t.TaskID) AS TotalTasks,
       COALESCE(dc.cnt, 0) AS TotalSubordinates
FROM subordinates s
JOIN Departments d ON s.DepartmentID = d.DepartmentID
JOIN Roles r ON s.RoleID = r.RoleID
LEFT JOIN Projects p ON p.DepartmentID = s.DepartmentID
LEFT JOIN Tasks t ON t.AssignedTo = s.EmployeeID
LEFT JOIN direct_count dc ON dc.ManagerID = s.EmployeeID
GROUP BY s.EmployeeID, s.Name, s.ManagerID, d.DepartmentName, r.RoleName, dc.cnt
ORDER BY s.Name;


-- ============================================
-- Задача 3
-- Менеджеры с подчинёнными (включая всю ветку подчинённости)
-- ============================================

WITH RECURSIVE descendants AS (
    SELECT EmployeeID AS AncestorID, EmployeeID
    FROM Employees

    UNION ALL

    SELECT d.AncestorID, e.EmployeeID
    FROM Employees e
    JOIN descendants d ON e.ManagerID = d.EmployeeID
),
sub_count AS (
    SELECT AncestorID, COUNT(*) - 1 AS TotalSubordinates
    FROM descendants
    GROUP BY AncestorID
)
SELECT e.EmployeeID, e.Name AS EmployeeName, e.ManagerID,
       d.DepartmentName, r.RoleName,
       STRING_AGG(DISTINCT p.ProjectName, ', ') AS ProjectNames,
       STRING_AGG(DISTINCT t.TaskName, ', ') AS TaskNames,
       sc.TotalSubordinates
FROM Employees e
JOIN Roles r ON e.RoleID = r.RoleID
JOIN Departments d ON e.DepartmentID = d.DepartmentID
JOIN sub_count sc ON sc.AncestorID = e.EmployeeID
LEFT JOIN Projects p ON p.DepartmentID = e.DepartmentID
LEFT JOIN Tasks t ON t.AssignedTo = e.EmployeeID
WHERE r.RoleName = 'Менеджер'
  AND sc.TotalSubordinates > 0
GROUP BY e.EmployeeID, e.Name, e.ManagerID, d.DepartmentName, r.RoleName, sc.TotalSubordinates
ORDER BY e.Name;
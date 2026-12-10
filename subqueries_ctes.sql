DROP TABLE IF EXISTS project_assignments;
DROP TABLE IF EXISTS staff;

CREATE TABLE staff (
    staff_id INT PRIMARY KEY,
    staff_name TEXT NOT NULL,
    dept TEXT NOT NULL,
    manager_id INT REFERENCES staff(staff_id),
    salary NUMERIC(10, 2) NOT NULL
);

CREATE TABLE project_assignments (
    assignment_id INT PRIMARY KEY,
    project_name TEXT NOT NULL,
    staff_id INT
);

INSERT INTO staff (staff_id, staff_name, dept, manager_id, salary) VALUES
    (1, 'Aarav', 'Data', NULL, 130000),
    (2, 'Meera', 'Data', 1,    95000),
    (3, 'Rohan', 'Data', 2,    80000),
    (4, 'Priya', 'Ops',  1,    110000),
    (5, 'Kabir', 'Ops',  4,    70000);

INSERT INTO project_assignments (assignment_id, project_name, staff_id) VALUES
    (1, 'Migration', 1),
    (2, 'Migration', 2),
    (3, 'Audit',     4),
    (4, 'Unassigned', NULL);

SELECT s1.staff_name, s1.dept, s1.salary
FROM staff s1
WHERE s1.salary > (
    SELECT AVG(s2.salary)
    FROM staff s2
    WHERE s2.dept = s1.dept
);

SELECT staff_name
FROM staff
WHERE staff_id NOT IN (SELECT staff_id FROM project_assignments);

SELECT s.staff_name
FROM staff s
WHERE NOT EXISTS (
    SELECT 1
    FROM project_assignments pa
    WHERE pa.staff_id = s.staff_id
);

WITH dept_stats AS (
    SELECT dept, AVG(salary) AS avg_sal, MAX(salary) AS max_sal
    FROM staff
    GROUP BY dept
)
SELECT s.staff_name, s.dept, s.salary, ROUND(d.avg_sal, 2) AS dept_avg
FROM staff s
JOIN dept_stats d ON s.dept = d.dept
WHERE s.salary >= d.avg_sal
ORDER BY s.dept, s.salary DESC;

WITH RECURSIVE org_tree AS (
    SELECT staff_id, staff_name, manager_id, 1 AS level, CAST(staff_name AS TEXT) AS chain
    FROM staff
    WHERE manager_id IS NULL

    UNION ALL

    SELECT s.staff_id, s.staff_name, s.manager_id, ot.level + 1, ot.chain || ' -> ' || s.staff_name
    FROM staff s
    JOIN org_tree ot ON s.manager_id = ot.staff_id
)
SELECT level, staff_name, chain
FROM org_tree
ORDER BY level, staff_id;

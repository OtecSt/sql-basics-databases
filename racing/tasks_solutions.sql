-- ============================================
-- База данных: Racing
-- ============================================

-- ============================================
-- Задача 1
-- Лучший автомобиль (по средней позиции) в каждом классе
-- ============================================

WITH car_stats AS (
    SELECT c.name AS car_name, c.class AS car_class,
           AVG(r.position) AS average_position, COUNT(*) AS race_count
    FROM Cars c
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, c.class
),
ranked AS (
    SELECT *, RANK() OVER (PARTITION BY car_class ORDER BY average_position) AS rnk
    FROM car_stats
)
SELECT car_name, car_class, average_position, race_count
FROM ranked
WHERE rnk = 1
ORDER BY average_position;


-- ============================================
-- Задача 2
-- Автомобиль с наименьшей средней позицией среди всех машин
-- ============================================

WITH car_stats AS (
    SELECT c.name AS car_name, c.class AS car_class,
           AVG(r.position) AS average_position, COUNT(*) AS race_count
    FROM Cars c
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, c.class
)
SELECT cs.car_name, cs.car_class, cs.average_position, cs.race_count,
       cl.country AS car_country
FROM car_stats cs
JOIN Classes cl ON cs.car_class = cl.class
ORDER BY cs.average_position, cs.car_name
LIMIT 1;


-- ============================================
-- Задача 3
-- Классы с наименьшей средней позицией (по среднему среди машин класса),
-- вывод всех машин этих классов
-- ============================================

WITH car_stats AS (
    SELECT c.name AS car_name, c.class AS car_class,
           AVG(r.position) AS average_position, COUNT(*) AS race_count
    FROM Cars c
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, c.class
),
class_stats AS (
    SELECT car_class, AVG(average_position) AS class_avg, SUM(race_count) AS total_races
    FROM car_stats
    GROUP BY car_class
),
min_avg AS (
    SELECT MIN(class_avg) AS m FROM class_stats
)
SELECT cs.car_name, cs.car_class, cs.average_position, cs.race_count,
       cl.country AS car_country, clst.total_races
FROM car_stats cs
JOIN class_stats clst ON cs.car_class = clst.car_class
JOIN Classes cl ON cs.car_class = cl.class
WHERE clst.class_avg = (SELECT m FROM min_avg)
ORDER BY cs.car_name;


-- ============================================
-- Задача 4
-- Автомобили лучше среднего по своему классу (классы из 2+ машин)
-- ============================================

WITH car_stats AS (
    SELECT c.name AS car_name, c.class AS car_class,
           AVG(r.position) AS average_position, COUNT(*) AS race_count
    FROM Cars c
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, c.class
),
class_avg AS (
    SELECT car_class, AVG(average_position) AS avg_pos, COUNT(*) AS car_count
    FROM car_stats
    GROUP BY car_class
)
SELECT cs.car_name, cs.car_class, cs.average_position, cs.race_count,
       cl.country AS car_country
FROM car_stats cs
JOIN class_avg ca ON cs.car_class = ca.car_class
JOIN Classes cl ON cs.car_class = cl.class
WHERE ca.car_count >= 2
  AND cs.average_position < ca.avg_pos
ORDER BY cs.car_class, cs.average_position;


-- ============================================
-- Задача 5
-- Классы с наибольшим числом машин с low average_position (> 3.0)
-- ============================================

WITH car_stats AS (
    SELECT c.name AS car_name, c.class AS car_class,
           AVG(r.position) AS average_position, COUNT(*) AS race_count
    FROM Cars c
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, c.class
),
class_info AS (
    SELECT car_class,
           SUM(race_count) AS total_races,
           SUM(CASE WHEN average_position > 3.0 THEN 1 ELSE 0 END) AS low_position_count
    FROM car_stats
    GROUP BY car_class
)
SELECT cs.car_name, cs.car_class, cs.average_position, cs.race_count,
       cl.country AS car_country, ci.total_races, ci.low_position_count
FROM car_stats cs
JOIN class_info ci ON cs.car_class = ci.car_class
JOIN Classes cl ON cs.car_class = cl.class
WHERE ci.low_position_count >= 1
  AND cs.average_position > 3.0
ORDER BY ci.low_position_count DESC, cs.car_class;
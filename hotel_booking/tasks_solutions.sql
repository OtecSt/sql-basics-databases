-- ============================================
-- База данных: Hotel Booking
-- ============================================

-- ============================================
-- Задача 1
-- Клиенты с более чем 2 бронированиями в разных отелях,
-- список отелей и средняя длительность пребывания
-- ============================================

SELECT cu.name, cu.email, cu.phone,
       COUNT(*) AS total_bookings,
       STRING_AGG(DISTINCT h.name, ', ') AS hotels,
       AVG(b.check_out_date - b.check_in_date) AS avg_stay
FROM Booking b
JOIN Customer cu ON b.ID_customer = cu.ID_customer
JOIN Room r ON b.ID_room = r.ID_room
JOIN Hotel h ON r.ID_hotel = h.ID_hotel
GROUP BY cu.ID_customer, cu.name, cu.email, cu.phone
HAVING COUNT(*) > 2 AND COUNT(DISTINCT h.ID_hotel) > 1
ORDER BY total_bookings DESC;


-- ============================================
-- Задача 2
-- Клиенты с > 2 бронированиями в разных отелях И тратами > 500$
-- ============================================

WITH booking_cost AS (
    SELECT b.ID_booking, b.ID_customer, r.ID_hotel,
           r.price * (b.check_out_date - b.check_in_date) AS cost
    FROM Booking b
    JOIN Room r ON b.ID_room = r.ID_room
),
cust_agg AS (
    SELECT ID_customer,
           COUNT(*) AS total_bookings,
           COUNT(DISTINCT ID_hotel) AS unique_hotels,
           SUM(cost) AS total_spent
    FROM booking_cost
    GROUP BY ID_customer
)
SELECT cu.ID_customer, cu.name, ca.total_bookings, ca.total_spent, ca.unique_hotels
FROM cust_agg ca
JOIN Customer cu ON ca.ID_customer = cu.ID_customer
WHERE ca.total_bookings > 2
  AND ca.unique_hotels > 1
  AND ca.total_spent > 500
ORDER BY ca.total_spent ASC;


-- ============================================
-- Задача 3
-- Категоризация отелей по средней цене номера и определение
-- предпочитаемого типа отеля для каждого клиента
-- ============================================

WITH hotel_avg AS (
    SELECT ID_hotel, AVG(price) AS avg_price
    FROM Room
    GROUP BY ID_hotel
),
hotel_cat AS (
    SELECT h.ID_hotel, h.name,
           CASE WHEN ha.avg_price < 175 THEN 'Дешевый'
                WHEN ha.avg_price <= 300 THEN 'Средний'
                ELSE 'Дорогой' END AS category
    FROM Hotel h
    JOIN hotel_avg ha ON h.ID_hotel = ha.ID_hotel
),
cust_hotel AS (
    SELECT DISTINCT b.ID_customer, hc.ID_hotel, hc.name AS hotel_name, hc.category
    FROM Booking b
    JOIN Room r ON b.ID_room = r.ID_room
    JOIN hotel_cat hc ON r.ID_hotel = hc.ID_hotel
),
cust_pref AS (
    SELECT ID_customer,
           CASE WHEN MAX(CASE WHEN category = 'Дорогой' THEN 1 ELSE 0 END) = 1 THEN 'Дорогой'
                WHEN MAX(CASE WHEN category = 'Средний' THEN 1 ELSE 0 END) = 1 THEN 'Средний'
                ELSE 'Дешевый' END AS preferred_hotel_type
    FROM cust_hotel
    GROUP BY ID_customer
)
SELECT cu.ID_customer, cu.name, cp.preferred_hotel_type,
       STRING_AGG(DISTINCT ch.hotel_name, ',' ORDER BY ch.hotel_name) AS visited_hotels
FROM cust_pref cp
JOIN Customer cu ON cp.ID_customer = cu.ID_customer
JOIN cust_hotel ch ON ch.ID_customer = cp.ID_customer
GROUP BY cu.ID_customer, cu.name, cp.preferred_hotel_type
ORDER BY CASE cp.preferred_hotel_type
             WHEN 'Дешевый' THEN 1
             WHEN 'Средний' THEN 2
             ELSE 3 END;
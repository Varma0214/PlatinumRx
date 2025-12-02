-- 1. For every user in the system, get the user_id and last booked room_no 
SELECT user_id, room_no
FROM (
    SELECT 
        u.user_id,
        b.room_no,
        b.booking_date,
        ROW_NUMBER() OVER (PARTITION BY u.user_id ORDER BY b.booking_date DESC) rn
    FROM users u LEFT JOIN bookings b ON u.user_id = b.user_id
) t WHERE rn = 1;

-- 2. Get booking_id and total billing amount of every booking created in November, 2021 
SELECT b.booking_id,
       SUM(bc.item_quantity * i.item_rate) total_amount
FROM bookings b
JOIN booking_commercials bc ON b.booking_id = bc.booking_id
JOIN items i ON bc.item_id = i.item_id
WHERE b.booking_date >= '2021-11-01' AND b.booking_date < '2021-12-01'
GROUP BY b.booking_id;

--3. Get bill_id and bill amount of all the bills raised in October, 2021 having bill amount >1000
SELECT bc.bill_id,
       SUM(bc.item_quantity * i.item_rate) bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE bc.bill_date >= '2021-10-01' AND bc.bill_date < '2021-11-01'
GROUP BY bc.bill_id HAVING bill_amount > 1000;

-- 4. Determine the most ordered and least ordered item of each month of year 2021 

WITH totals AS (
    SELECT EXTRACT(YEAR FROM bill_date) yr,
           EXTRACT(MONTH FROM bill_date) mn,
           item_id,
           SUM(item_quantity) qty
    FROM booking_commercials
    WHERE bill_date BETWEEN '2021-01-01' AND '2021-12-31'
    GROUP BY yr, mn, item_id
),
ranked AS (
    SELECT *, 
        RANK() OVER (PARTITION BY yr,mn ORDER BY qty DESC) rnk_most,
        RANK() OVER (PARTITION BY yr,mn ORDER BY qty ASC) rnk_least
    FROM totals
)
SELECT * 
FROM ranked 
WHERE rnk_most = 1 OR rnk_least = 1;

-- 5. Find the customers with the second highest bill value of each month of year 2021
WITH totals AS (
    SELECT bc.bill_id, b.user_id,
        EXTRACT(YEAR FROM bc.bill_date) yr,
        EXTRACT(MONTH FROM bc.bill_date) mn,
        SUM(bc.item_quantity * i.item_rate) amount
    FROM booking_commercials bc
    JOIN bookings b ON bc.booking_id = b.booking_id
    JOIN items i ON bc.item_id = i.item_id
    WHERE bc.bill_date BETWEEN '2021-01-01' AND '2021-12-31'
    GROUP BY 1,2,3,4
),
ranked AS (
    SELECT *, 
        DENSE_RANK() OVER (PARTITION BY yr,mn ORDER BY amount DESC) rnk
    FROM totals
)
SELECT * FROM ranked WHERE rnk = 2;

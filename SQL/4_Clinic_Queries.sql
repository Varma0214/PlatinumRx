-- 1. Find the revenue we got from each sales channel in a given year 

SELECT sales_channel, SUM(amount) revenue
FROM clinic_sales
WHERE datetime BETWEEN '2021-01-01' AND '2021-12-31'
GROUP BY sales_channel;

-- 2. Find top 10 the most valuable customers for a given year 
SELECT cs.uid, c.name, SUM(cs.amount) total_spent
FROM clinic_sales cs
JOIN customer c ON cs.uid = c.uid
WHERE datetime BETWEEN '2021-01-01' AND '2021-12-31'
GROUP BY cs.uid, c.name
ORDER BY total_spent DESC LIMIT 10;

-- 3. Find month wise revenue, expense, profit , status (profitable / not-profitable) for a given year
WITH r AS (
    SELECT MONTH(datetime) mn, SUM(amount) revenue 
    FROM clinic_sales 
    WHERE YEAR(datetime)=2021 GROUP BY mn),
e AS (
    SELECT MONTH(datetime) mn, SUM(amount) expense 
    FROM expenses 
    WHERE YEAR(datetime)=2021 GROUP BY mn)
SELECT COALESCE(r.mn,e.mn) month,
       COALESCE(revenue,0) revenue,
       COALESCE(expense,0) expense,
       COALESCE(revenue,0)-COALESCE(expense,0) profit,
       CASE WHEN COALESCE(revenue,0)>COALESCE(expense,0)
            THEN 'profitable'
            ELSE 'not-profitable'
       END status
FROM r LEFT JOIN e USING(mn)
UNION
SELECT COALESCE(r.mn,e.mn), ...
ORDER BY month;

--  4. For each city find the most profitable clinic for a given month 

WITH p AS (
SELECT c.city, cs.cid,
SUM(cs.amount) - IFNULL((SELECT SUM(amount) FROM expenses e WHERE e.cid=cs.cid AND MONTH(e.datetime)=9),0) profit
FROM clinic_sales cs
JOIN clinics c ON cs.cid=c.cid
WHERE MONTH(cs.datetime)=9 AND YEAR(cs.datetime)=2021
GROUP BY c.city, cs.cid
)
SELECT * FROM (
    SELECT city,cid,profit,
    RANK() OVER(PARTITION BY city ORDER BY profit DESC) rnk
    FROM p) t WHERE rnk=1;

-- 5. For each state find the second least profitable clinic for a given month
WITH p AS (
SELECT c.state, cs.cid,
SUM(cs.amount) - IFNULL((SELECT SUM(amount) FROM expenses e WHERE e.cid=cs.cid AND MONTH(e.datetime)=9),0) profit
FROM clinic_sales cs
JOIN clinics c ON cs.cid=c.cid
WHERE MONTH(cs.datetime)=9 AND YEAR(cs.datetime)=2021
GROUP BY c.state, cs.cid
)
SELECT * FROM (
    SELECT state,cid,profit,
    DENSE_RANK() OVER(PARTITION BY state ORDER BY profit ASC) rnk
    FROM p) t WHERE rnk=2;

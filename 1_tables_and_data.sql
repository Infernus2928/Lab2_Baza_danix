DROP TABLE IF EXISTS Unpaid_declared;
-- Задание 1. Выбрать почтовые отделения, в которых присутствуют факты неоплаты
-- корреспонденции с объявленной ценностью.
SELECT DISTINCT p.Office_ID, p.City, p.District, p.Address, p.Postal_code, p.Phone
FROM Post_offices p
JOIN Correspondence_intake c ON c.Office_ID = p.Office_ID
WHERE c.Paid = FALSE
  AND c.Declared_value > 0
ORDER BY p.Office_ID;

-- Задание 2. Выбрать трек-номера отправлений, итоговая стоимость которых
-- более чем в два раза превышает объявленную ценность.
SELECT DISTINCT c.Track_number, p.City, p.Address,
       c.Declared_value, c.Total_cost,
       ROUND(c.Total_cost / c.Declared_value, 2) AS cost_to_value_ratio
FROM Correspondence_intake c
JOIN Post_offices p ON p.Office_ID = c.Office_ID
WHERE c.Declared_value > 0
  AND c.Total_cost > 2 * c.Declared_value
ORDER BY c.Track_number;

-- Задание 3. Создать таблицу, содержащую данные 1 запроса с указанием
-- трек-номеров и даты отправки корреспонденции.
SELECT p.Office_ID, p.Address, p.City, p.District, p.Postal_code, p.Phone,
       c.Track_number, c.Received_at, c.Sent_at
INTO Unpaid_declared
FROM Post_offices p
JOIN Correspondence_intake c ON c.Office_ID = p.Office_ID
WHERE c.Paid = FALSE
  AND c.Declared_value > 0;

-- Задание 4. Добавить в таблицу отделения, осуществлявшие прием корреспонденции
-- в осенний период.
INSERT INTO Unpaid_declared
       (Office_ID, Address, City, District, Postal_code, Phone, Track_number, Received_at, Sent_at)
SELECT p.Office_ID, p.Address, p.City, p.District, p.Postal_code, p.Phone,
       c.Track_number, c.Received_at, c.Sent_at
FROM Post_offices p
JOIN Correspondence_intake c ON c.Office_ID = p.Office_ID
WHERE EXTRACT(MONTH FROM c.Received_at) IN (9, 10, 11)
  AND NOT EXISTS (
      SELECT 1 FROM Unpaid_declared u
      WHERE u.Track_number = c.Track_number
        AND u.Received_at = c.Received_at
  );
  
-- Задание 5. В созданной таблице всем почтовым отделениям с индексом,
-- начинающимся на 115, добавить в адрес «г. Москва».
UPDATE Unpaid_declared
SET Address = CONCAT('г. Москва, ', Address)
WHERE Postal_code LIKE '115%'
  AND Address NOT LIKE 'г. Москва%';
  
-- Задание 6. Удалить из созданной таблицы все отделения, в которых трек-номера
-- сообщений содержат какие-либо символы, кроме цифр.
DELETE FROM Unpaid_declared
WHERE Office_ID IN (
    SELECT Office_ID
    FROM Unpaid_declared
    WHERE Track_number ~ '[^0-9]'
);

-- Задание 7. Посчитать количество принятых посылок в будни после 18:00
-- в каждом городе для каждого отделения.
SELECT p.City, p.Office_ID, p.Address,
       COUNT(*)                    AS parcels_count,
       SUM(c.Total_cost)           AS total_sum,
       ROUND(AVG(c.Total_cost), 2) AS avg_cost
FROM Post_offices p
JOIN Correspondence_intake c ON c.Office_ID = p.Office_ID
WHERE EXTRACT(ISODOW FROM c.Received_at) BETWEEN 1 AND 5
  AND EXTRACT(HOUR FROM c.Received_at) >= 18
GROUP BY p.City, p.Office_ID, p.Address
ORDER BY p.City, p.Office_ID;

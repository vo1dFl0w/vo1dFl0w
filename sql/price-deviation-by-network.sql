-- Среднее отклонение цен каждой торговой сети от рынка.
-- СУБД: ClickHouse. Названия таблиц, полей и значения фильтров изменены.

WITH
-- 1. Исходные данные с теми же фильтрами, что и в запросе к API
filtered_prices AS (
    SELECT
        network_id,
        good_id,
        price
    FROM prices
    PREWHERE price_date = '2026-01-15'
    WHERE country_id = 1
      AND city_id = 10
      AND good_id IN (
          SELECT good_id
          FROM good_brands FINAL
          WHERE trim(brand) = 'Brand A'
      )
),

-- 2. Средняя цена каждого товара внутри каждой сети
network_good_prices AS (
    SELECT
        network_id,
        good_id,
        avg(price) AS network_avg_price
    FROM filtered_prices
    GROUP BY
        network_id,
        good_id
),

-- 3. Средняя цена каждого товара по всем сетям
market_good_prices AS (
    SELECT
        good_id,
        avg(price) AS market_avg_price
    FROM filtered_prices
    GROUP BY good_id
),

-- 4. Ценовой индекс товара: цена в сети относительно рынка
price_indexes AS (
    SELECT
        n.network_id AS network_id,
        n.good_id AS good_id,
        n.network_avg_price / m.market_avg_price AS price_index
    FROM network_good_prices AS n
    INNER JOIN market_good_prices AS m
        ON n.good_id = m.good_id
    WHERE m.market_avg_price != 0
),

-- 5. Средний ценовой индекс каждой сети
network_avg_indexes AS (
    SELECT
        network_id,
        count() AS goods_count,
        avg(price_index) AS avg_price_index
    FROM price_indexes
    GROUP BY network_id
)

-- 6. Отклонение от рынка в процентах
SELECT
    network_id,
    goods_count,
    round(avg_price_index, 6) AS avg_price_index,
    round((avg_price_index - 1) * 100, 4) AS avg_price_deviation
FROM network_avg_indexes
ORDER BY network_id;

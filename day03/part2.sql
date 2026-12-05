-- reading in input
CREATE TEMP TABLE input (value STRING);
INSERT INTO input VALUES (TRIM(readfile('input.in'), char(10)));

CREATE TEMP TABLE trees (x INTEGER, y INTEGER);

WITH RECURSIVE
    nn (x, y, ch, rest)
AS (
    SELECT
        0,
        0,
        (SELECT SUBSTR(input.value, 1, 1)  FROM input),
        (SELECT SUBSTR(input.value, 2) FROM input)
    UNION ALL
    SELECT
        CASE SUBSTR(nn.rest, 1, 1)
            WHEN char(10) THEN -1
            ELSE nn.x + 1
        END,
        CASE SUBSTR(nn.rest, 1, 1)
            WHEN char(10) THEN nn.y + 1
            ELSE nn.y
        END,
        SUBSTR(nn.rest, 1, 1),
        SUBSTR(nn.rest, 2)
    FROM nn
    WHERE LENGTH(nn.rest) > 0
)
INSERT INTO trees (x, y)
SELECT nn.x, nn.y
FROM nn
WHERE ch = '#';

DROP TABLE input;


-- solving puzzle
SELECT COUNT(*) / 4 AS part2
FROM trees t1
INNER JOIN trees t2
ON t1.x <> t2.x OR t1.y <> t2.y
INNER JOIN trees t3
ON t3.x = t2.x + t1.y - t2.y AND t3.y = t2.y + t2.x - t1.x
INNER JOIN trees t4
ON t4.x = t3.x + t2.y - t3.y AND t4.y = t3.y + t3.x - t2.x;

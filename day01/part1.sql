-- reading in input
CREATE TEMP TABLE input (value STRING);
INSERT INTO input VALUES (TRIM(readfile('input.in'), char(10)));

CREATE TEMP TABLE lines (n INTEGER);

WITH RECURSIVE
    nn (s, rest)
AS (
    SELECT
        (SELECT SUBSTR(input.value, 0, INSTR(input.value, char(10))) FROM input),
        (SELECT SUBSTR(input.value, INSTR(input.value, char(10)) + 1) FROM input)
    UNION ALL
    SELECT
        CASE INSTR(nn.rest, char(10))
            WHEN 0 THEN nn.rest
            ELSE SUBSTR(nn.rest, 0, INSTR(nn.rest, char(10)))
        END,
        CASE INSTR(nn.rest, char(10))
            WHEN 0 THEN ''
            ELSE SUBSTR(nn.rest, INSTR(nn.rest, char(10)) + 1)
        END
    FROM nn
    WHERE LENGTH(nn.rest) > 0
)
INSERT INTO lines (n)
SELECT nn.s FROM nn;

DROP TABLE input;


-- solving puzzle
WITH RECURSIVE
three_common AS (
    SELECT n
    FROM lines
    GROUP BY n
    ORDER BY count(n) DESC
    LIMIT 3
),
ordered AS (
    SELECT
        n,
        ROW_NUMBER() OVER (ORDER BY n) AS rn
    FROM three_common
),
multiplied(rn, prod) AS (
    SELECT 1, n FROM ordered WHERE rn = 1
    UNION ALL
    SELECT o.rn, r.prod * o.n
    FROM multiplied r
    JOIN ordered o ON o.rn = r.rn + 1
)
SELECT prod AS part1
FROM multiplied
ORDER BY rn DESC
LIMIT 1;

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
SELECT COUNT(*) AS part1
FROM trees ul
INNER JOIN trees ur
ON ur.y = ul.y AND ur.x > ul.x
INNER JOIN trees dl
ON dl.x = ul.x AND dl.y = ul.y + ur.x - ul.x
INNER JOIN trees dr
ON dr.x = ur.x AND dr.y = dl.y;

-- reading in input
CREATE TEMP TABLE input (value STRING);
INSERT INTO input VALUES (TRIM(readfile('input.in'), char(10)));

CREATE TEMP TABLE steps (s STRING);

WITH RECURSIVE
    nn (s, rest)
AS (
    SELECT
        (SELECT SUBSTR(input.value, 1, 1)  FROM input),
        (SELECT SUBSTR(input.value, 2) FROM input)
    UNION ALL
    SELECT
        SUBSTR(nn.rest, 1, 1),
        SUBSTR(nn.rest, 2)
    FROM nn
    WHERE LENGTH(nn.rest) > 0
)
INSERT INTO steps (s)
SELECT nn.s FROM nn;

DROP TABLE input;


-- solving puzzle
CREATE TEMP TABLE colors (
    c STRING,
    i INTEGER
);

INSERT INTO colors VALUES
    ('r', 6),
    ('o', 1),
    ('y', 2),
    ('g', 3),
    ('b', 4),
    ('v', 5);

WITH
started AS (
    SELECT 'r' AS s
    UNION ALL
    SELECT s from steps AS s
),
atoa AS (
    SELECT SUM(v) AS v
    FROM (
        SELECT s, (COUNT(s) - 1) * 6 AS v
        FROM started
        GROUP BY s
    )
),
ordered AS (
    SELECT
        s,
        ROW_NUMBER() OVER () AS i
    FROM (
        SELECT DISTINCT s
        FROM started
        ORDER BY (SELECT i FROM colors WHERE c = s) DESC
    )
),
slid AS (
    SELECT
        (SELECT i FROM colors WHERE c = a.s) AS src,
        (SELECT i FROM colors WHERE c = b.s) AS dst
    FROM ordered a
    INNER JOIN ordered b
    ON a.i + 1 = b.i
),
dists AS (
    SELECT SUM(d) as v
    FROM (
        SELECT
            CASE dst - src <= 0
                WHEN 0 THEN dst - src
                ELSE 6 + dst - src
            END AS d
        FROM slid
    )
)
SELECT atoa.v + dists.v AS part2
FROM atoa, dists;

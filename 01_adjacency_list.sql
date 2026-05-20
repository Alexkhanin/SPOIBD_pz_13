DROP TABLE IF EXISTS tree_nodes_adjacency CASCADE;

CREATE TABLE tree_nodes_adjacency (
    id          BIGINT PRIMARY KEY,
    value       VARCHAR(255) NOT NULL,

    parent_id   BIGINT NULL,
    side        VARCHAR(5) NULL CHECK (side IN ('left', 'right')),

    FOREIGN KEY (parent_id) REFERENCES tree_nodes_adjacency(id),

    UNIQUE (parent_id, side),

    CHECK (
        (parent_id IS NULL AND side IS NULL)
        OR
        (parent_id IS NOT NULL AND side IS NOT NULL)
    )
);

INSERT INTO tree_nodes_adjacency (id, value, parent_id, side) VALUES
(1, 'A', NULL, NULL),
(2, 'B', 1, 'left'),
(3, 'C', 1, 'right'),
(4, 'D', 2, 'left');

SELECT *
FROM tree_nodes_adjacency
WHERE parent_id = 1
ORDER BY side;

WITH RECURSIVE subtree AS (
    SELECT id, value, parent_id, side, 0 AS depth
    FROM tree_nodes_adjacency
    WHERE id = 1

    UNION ALL

    SELECT n.id, n.value, n.parent_id, n.side, s.depth + 1
    FROM tree_nodes_adjacency n
    JOIN subtree s ON n.parent_id = s.id
)
SELECT *
FROM subtree
ORDER BY depth, id;

WITH RECURSIVE parents AS (
    SELECT id, value, parent_id, side, 0 AS depth
    FROM tree_nodes_adjacency
    WHERE id = 4

    UNION ALL

    SELECT n.id, n.value, n.parent_id, n.side, p.depth + 1
    FROM tree_nodes_adjacency n
    JOIN parents p ON p.parent_id = n.id
)
SELECT *
FROM parents
ORDER BY depth DESC;

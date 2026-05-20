DROP TABLE IF EXISTS tree_paths CASCADE;
DROP TABLE IF EXISTS tree_nodes_closure CASCADE;

CREATE TABLE tree_nodes_closure (
    id        BIGINT PRIMARY KEY,
    value     VARCHAR(255) NOT NULL,

    parent_id BIGINT NULL,
    side      VARCHAR(5) NULL CHECK (side IN ('left', 'right')),

    FOREIGN KEY (parent_id) REFERENCES tree_nodes_closure(id),

    UNIQUE (parent_id, side),

    CHECK (
        (parent_id IS NULL AND side IS NULL)
        OR
        (parent_id IS NOT NULL AND side IS NOT NULL)
    )
);

CREATE TABLE tree_paths (
    ancestor_id   BIGINT NOT NULL,
    descendant_id BIGINT NOT NULL,
    depth         INT NOT NULL,

    PRIMARY KEY (ancestor_id, descendant_id),

    FOREIGN KEY (ancestor_id) REFERENCES tree_nodes_closure(id) ON DELETE CASCADE,
    FOREIGN KEY (descendant_id) REFERENCES tree_nodes_closure(id) ON DELETE CASCADE,

    CHECK (depth >= 0)
);

CREATE INDEX idx_tree_paths_descendant
ON tree_paths(descendant_id);

CREATE INDEX idx_tree_paths_ancestor
ON tree_paths(ancestor_id);

INSERT INTO tree_nodes_closure (id, value, parent_id, side) VALUES
(1, 'A', NULL, NULL),
(2, 'B', 1, 'left'),
(3, 'C', 1, 'right'),
(4, 'D', 2, 'left');

INSERT INTO tree_paths (ancestor_id, descendant_id, depth) VALUES
(1, 1, 0),
(1, 2, 1),
(1, 3, 1),
(1, 4, 2),

(2, 2, 0),
(2, 4, 1),

(3, 3, 0),

(4, 4, 0);

SELECT n.*, p.depth
FROM tree_nodes_closure n
JOIN tree_paths p ON p.descendant_id = n.id
WHERE p.ancestor_id = 1
ORDER BY p.depth, n.id;

SELECT n.*, p.depth
FROM tree_nodes_closure n
JOIN tree_paths p ON p.descendant_id = n.id
WHERE p.ancestor_id = 2
  AND p.depth > 0
ORDER BY p.depth, n.id;

SELECT n.*, p.depth
FROM tree_nodes_closure n
JOIN tree_paths p ON p.ancestor_id = n.id
WHERE p.descendant_id = 4
ORDER BY p.depth DESC;

INSERT INTO tree_nodes_closure (id, value, parent_id, side)
VALUES (5, 'E', 2, 'right');

INSERT INTO tree_paths (ancestor_id, descendant_id, depth)
SELECT ancestor_id, 5, depth + 1
FROM tree_paths
WHERE descendant_id = 2

UNION ALL

SELECT 5, 5, 0;

SELECT n.*, p.ancestor_id, p.depth
FROM tree_nodes_closure n
JOIN tree_paths p ON p.descendant_id = n.id
ORDER BY n.id, p.depth DESC;

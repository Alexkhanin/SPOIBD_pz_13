DROP TABLE IF EXISTS tree_nodes_path CASCADE;

CREATE TABLE tree_nodes_path (
    id        BIGINT PRIMARY KEY,
    value     VARCHAR(255) NOT NULL,

    parent_id BIGINT NULL,
    side      VARCHAR(5) NULL CHECK (side IN ('left', 'right')),

    path      VARCHAR(1000) NOT NULL,
    depth     INT NOT NULL,

    FOREIGN KEY (parent_id) REFERENCES tree_nodes_path(id),

    UNIQUE (parent_id, side),
    UNIQUE (path),

    CHECK (
        (parent_id IS NULL AND side IS NULL)
        OR
        (parent_id IS NOT NULL AND side IS NOT NULL)
    )
);

CREATE INDEX idx_tree_nodes_path
ON tree_nodes_path(path);

INSERT INTO tree_nodes_path
(id, value, parent_id, side, path, depth) VALUES
(1, 'A', NULL, NULL, '/000001/', 0),
(2, 'B', 1, 'left', '/000001/000002/', 1),
(3, 'C', 1, 'right', '/000001/000003/', 1),
(4, 'D', 2, 'left', '/000001/000002/000004/', 2);

SELECT *
FROM tree_nodes_path
WHERE path LIKE '/000001/%'
ORDER BY path;

SELECT *
FROM tree_nodes_path
WHERE path LIKE '/000001/000002/%'
ORDER BY path;

SELECT parent.*
FROM tree_nodes_path node
JOIN tree_nodes_path parent
  ON node.path LIKE parent.path || '%'
WHERE node.id = 4
ORDER BY parent.depth;

INSERT INTO tree_nodes_path (id, value, parent_id, side, path, depth)
SELECT
    5,
    'E',
    parent.id,
    'right',
    parent.path || '000005/',
    parent.depth + 1
FROM tree_nodes_path parent
WHERE parent.id = 2;

SELECT *
FROM tree_nodes_path
ORDER BY path;

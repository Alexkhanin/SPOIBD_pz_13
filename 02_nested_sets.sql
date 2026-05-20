DROP TABLE IF EXISTS tree_nodes_nested_sets CASCADE;

CREATE TABLE tree_nodes_nested_sets (
    id        BIGINT PRIMARY KEY,
    value     VARCHAR(255) NOT NULL,

    parent_id BIGINT NULL,
    side      VARCHAR(5) NULL CHECK (side IN ('left', 'right')),

    lft       INT NOT NULL,
    rgt       INT NOT NULL,
    depth     INT NOT NULL,

    FOREIGN KEY (parent_id) REFERENCES tree_nodes_nested_sets(id),

    UNIQUE (parent_id, side),
    CHECK (lft < rgt),

    CHECK (
        (parent_id IS NULL AND side IS NULL)
        OR
        (parent_id IS NOT NULL AND side IS NOT NULL)
    )
);

INSERT INTO tree_nodes_nested_sets
(id, value, parent_id, side, lft, rgt, depth) VALUES
(1, 'A', NULL, NULL, 1, 8, 0),
(2, 'B', 1, 'left', 2, 5, 1),
(4, 'D', 2, 'left', 3, 4, 2),
(3, 'C', 1, 'right', 6, 7, 1);

SELECT child.*
FROM tree_nodes_nested_sets parent
JOIN tree_nodes_nested_sets child
  ON child.lft BETWEEN parent.lft AND parent.rgt
WHERE parent.id = 1
ORDER BY child.lft;

SELECT child.*
FROM tree_nodes_nested_sets parent
JOIN tree_nodes_nested_sets child
  ON child.lft > parent.lft
 AND child.rgt < parent.rgt
WHERE parent.id = 2
ORDER BY child.lft;

SELECT parent.*
FROM tree_nodes_nested_sets node
JOIN tree_nodes_nested_sets parent
  ON node.lft BETWEEN parent.lft AND parent.rgt
WHERE node.id = 4
ORDER BY parent.lft;

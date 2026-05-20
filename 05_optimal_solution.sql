DROP TABLE IF EXISTS binary_tree_closure CASCADE;
DROP TABLE IF EXISTS binary_tree_nodes CASCADE;

CREATE TABLE binary_tree_nodes (
    id        BIGSERIAL PRIMARY KEY,
    value     VARCHAR(255) NOT NULL,

    parent_id BIGINT NULL,
    side      VARCHAR(5) NULL CHECK (side IN ('left', 'right')),

    FOREIGN KEY (parent_id) REFERENCES binary_tree_nodes(id) ON DELETE CASCADE,

    UNIQUE (parent_id, side),

    CHECK (
        (parent_id IS NULL AND side IS NULL)
        OR
        (parent_id IS NOT NULL AND side IS NOT NULL)
    )
);

CREATE TABLE binary_tree_closure (
    ancestor_id   BIGINT NOT NULL,
    descendant_id BIGINT NOT NULL,
    depth         INT NOT NULL,

    PRIMARY KEY (ancestor_id, descendant_id),

    FOREIGN KEY (ancestor_id) REFERENCES binary_tree_nodes(id) ON DELETE CASCADE,
    FOREIGN KEY (descendant_id) REFERENCES binary_tree_nodes(id) ON DELETE CASCADE,

    CHECK (depth >= 0)
);

CREATE INDEX idx_binary_tree_closure_descendant
ON binary_tree_closure(descendant_id);

CREATE INDEX idx_binary_tree_closure_ancestor
ON binary_tree_closure(ancestor_id);

CREATE OR REPLACE FUNCTION add_binary_tree_node(
    node_value VARCHAR,
    parent_node_id BIGINT DEFAULT NULL,
    node_side VARCHAR DEFAULT NULL
)
RETURNS BIGINT
LANGUAGE plpgsql
AS $$
DECLARE
    new_node_id BIGINT;
BEGIN
    IF parent_node_id IS NULL AND node_side IS NOT NULL THEN
        RAISE EXCEPTION 'Корневой узел не должен иметь side';
    END IF;

    IF parent_node_id IS NOT NULL AND node_side IS NULL THEN
        RAISE EXCEPTION 'Дочерний узел должен иметь side: left или right';
    END IF;

    INSERT INTO binary_tree_nodes(value, parent_id, side)
    VALUES (node_value, parent_node_id, node_side)
    RETURNING id INTO new_node_id;

    IF parent_node_id IS NULL THEN
        INSERT INTO binary_tree_closure(ancestor_id, descendant_id, depth)
        VALUES (new_node_id, new_node_id, 0);
    ELSE
        INSERT INTO binary_tree_closure(ancestor_id, descendant_id, depth)
        SELECT ancestor_id, new_node_id, depth + 1
        FROM binary_tree_closure
        WHERE descendant_id = parent_node_id

        UNION ALL

        SELECT new_node_id, new_node_id, 0;
    END IF;

    RETURN new_node_id;
END;
$$;

CREATE OR REPLACE VIEW binary_tree_view AS
SELECT
    n.id,
    n.value,
    n.parent_id,
    n.side,
    root.ancestor_id AS root_id,
    root.depth
FROM binary_tree_nodes n
JOIN binary_tree_closure root
  ON root.descendant_id = n.id
WHERE root.depth = (
    SELECT MAX(depth)
    FROM binary_tree_closure c
    WHERE c.descendant_id = n.id
);

SELECT add_binary_tree_node('A', NULL, NULL);
SELECT add_binary_tree_node('B', 1, 'left');
SELECT add_binary_tree_node('C', 1, 'right');
SELECT add_binary_tree_node('D', 2, 'left'); 


SELECT *
FROM binary_tree_nodes
ORDER BY id;

SELECT *
FROM binary_tree_closure
ORDER BY ancestor_id, descendant_id;

SELECT *
FROM binary_tree_nodes
WHERE parent_id = 1
ORDER BY side;

SELECT n.*, c.depth
FROM binary_tree_nodes n
JOIN binary_tree_closure c ON c.descendant_id = n.id
WHERE c.ancestor_id = 1
ORDER BY c.depth, n.id;

SELECT n.*, c.depth
FROM binary_tree_nodes n
JOIN binary_tree_closure c ON c.descendant_id = n.id
WHERE c.ancestor_id = 2
ORDER BY c.depth, n.id;

SELECT n.*, c.depth
FROM binary_tree_nodes n
JOIN binary_tree_closure c ON c.ancestor_id = n.id
WHERE c.descendant_id = 4
ORDER BY c.depth DESC;

SELECT EXISTS (
    SELECT 1
    FROM binary_tree_closure
    WHERE ancestor_id = 1
      AND descendant_id = 4
) AS is_descendant;

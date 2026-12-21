-- Run this once in MySQL Workbench to enable full order tracking

-- Stores a timestamped log every time an order status changes
CREATE TABLE IF NOT EXISTS order_tracking (
    tracking_id   INT AUTO_INCREMENT PRIMARY KEY,
    order_id      INT NOT NULL,
    status        ENUM('placed','confirmed','shipped','delivered','cancelled') NOT NULL,
    changed_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    note          VARCHAR(255) DEFAULT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

-- Seed a 'placed' event for existing orders that don't have one (safe to re-run)
INSERT INTO order_tracking (order_id, status, changed_at, note)
SELECT o.order_id, 'placed', o.order_date, 'Order placed by buyer'
FROM orders o
WHERE o.order_date IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM order_tracking t
      WHERE t.order_id = o.order_id AND t.status = 'placed'
  );

-- No separate index needed: MySQL (InnoDB) indexes the foreign key column order_id.

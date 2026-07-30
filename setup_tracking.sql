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

-- Seed initial 'placed' events for all existing orders
INSERT IGNORE INTO order_tracking (order_id, status, changed_at, note)
SELECT order_id, 'placed', order_date, 'Order placed by buyer'
FROM orders
WHERE order_date IS NOT NULL;

-- Index for fast lookup
CREATE INDEX IF NOT EXISTS idx_tracking_order ON order_tracking(order_id);

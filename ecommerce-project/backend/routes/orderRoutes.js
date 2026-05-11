const express = require("express");
const { pool, query } = require("../db");
const authMiddleware = require("../middleware/authMiddleware");

const router = express.Router();

function normalizePaymentMethod(value) {
  return value === "credit_card" ? "credit_card" : "cash_on_delivery";
}

router.post("/checkout", authMiddleware, async (req, res, next) => {
  const connection = await pool.getConnection();

  try {
    const paymentMethod = normalizePaymentMethod(req.body.payment_method);

    await connection.beginTransaction();

    const [items] = await connection.execute(
      `SELECT
         ci.product_id,
         ci.quantity,
         p.name,
         p.price
       FROM cart_items ci
       JOIN products p ON p.id = ci.product_id
       WHERE ci.user_id = ?
       FOR UPDATE`,
      [req.user.id]
    );

    if (items.length === 0) {
      await connection.rollback();
      return res.status(400).json({ success: false, message: "Cart is empty" });
    }

    const total = items.reduce(
      (sum, item) => sum + Number(item.price) * Number(item.quantity),
      0
    );

    const [orderResult] = await connection.execute(
      `INSERT INTO orders (user_id, total_amount, payment_method, status)
       VALUES (?, ?, ?, ?)`,
      [req.user.id, total, paymentMethod, "placed"]
    );

    const orderId = orderResult.insertId;

    for (const item of items) {
      await connection.execute(
        `INSERT INTO order_items (order_id, product_id, product_name, price, quantity)
         VALUES (?, ?, ?, ?, ?)`,
        [
          orderId,
          item.product_id,
          item.name,
          Number(item.price),
          Number(item.quantity),
        ]
      );
    }

    await connection.execute("DELETE FROM cart_items WHERE user_id = ?", [req.user.id]);
    await connection.commit();

    res.status(201).json({
      success: true,
      message: "Order placed successfully",
      order: {
        id: orderId,
        total_amount: total,
        payment_method: paymentMethod,
        status: "placed",
        items,
      },
    });
  } catch (err) {
    await connection.rollback();
    next(err);
  } finally {
    connection.release();
  }
});

router.get("/", authMiddleware, async (req, res, next) => {
  try {
    const orders = await query(
      `SELECT id, total_amount, payment_method, status, created_at
       FROM orders
       WHERE user_id = ?
       ORDER BY created_at DESC`,
      [req.user.id]
    );

    if (orders.length === 0) {
      return res.json({ success: true, orders: [] });
    }

    const orderIds = orders.map((order) => order.id);
    const placeholders = orderIds.map(() => "?").join(",");
    const items = await query(
      `SELECT id, order_id, product_id, product_name, price, quantity
       FROM order_items
       WHERE order_id IN (${placeholders})
       ORDER BY id ASC`,
      orderIds
    );

    const ordersWithItems = orders.map((order) => ({
      ...order,
      items: items.filter((item) => item.order_id === order.id),
    }));

    res.json({ success: true, orders: ordersWithItems });
  } catch (err) {
    next(err);
  }
});

module.exports = router;

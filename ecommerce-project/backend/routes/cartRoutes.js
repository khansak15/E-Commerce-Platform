const express = require("express");
const { query } = require("../db");
const authMiddleware = require("../middleware/authMiddleware");

const router = express.Router();

async function getCart(userId) {
  const rows = await query(
    `SELECT
       ci.id,
       ci.product_id,
       ci.quantity,
       p.name,
       p.price,
       p.image_url,
       p.category
     FROM cart_items ci
     JOIN products p ON p.id = ci.product_id
     WHERE ci.user_id = ?
     ORDER BY ci.id ASC`,
    [userId]
  );

  const items = rows.map((item) => ({
    id: item.id,
    product_id: item.product_id,
    name: item.name,
    price: Number(item.price),
    image_url: item.image_url,
    category: item.category,
    quantity: Number(item.quantity),
    subtotal: Number(item.price) * Number(item.quantity),
  }));

  return {
    items,
    total: items.reduce((sum, item) => sum + item.subtotal, 0),
  };
}

router.get("/", authMiddleware, async (req, res, next) => {
  try {
    const cart = await getCart(req.user.id);
    res.json({ success: true, cart });
  } catch (err) {
    next(err);
  }
});

router.post("/add", authMiddleware, async (req, res, next) => {
  try {
    const productId = Number(req.body.product_id || req.body.productId);
    const quantity = Number(req.body.quantity || 1);

    if (!Number.isInteger(productId) || productId < 1) {
      return res.status(400).json({ success: false, message: "Valid product_id is required" });
    }

    if (!Number.isInteger(quantity) || quantity < 1) {
      return res.status(400).json({ success: false, message: "Quantity must be at least 1" });
    }

    const products = await query("SELECT id FROM products WHERE id = ?", [productId]);
    if (!products[0]) {
      return res.status(404).json({ success: false, message: "Product not found" });
    }

    await query(
      `INSERT INTO cart_items (user_id, product_id, quantity)
       VALUES (?, ?, ?)
       ON DUPLICATE KEY UPDATE
         quantity = quantity + VALUES(quantity),
         updated_at = CURRENT_TIMESTAMP`,
      [req.user.id, productId, quantity]
    );

    const cart = await getCart(req.user.id);
    res.status(201).json({ success: true, message: "Product added to cart", cart });
  } catch (err) {
    next(err);
  }
});

router.put("/update/:id", authMiddleware, async (req, res, next) => {
  try {
    const cartItemId = Number(req.params.id);
    const quantity = Number(req.body.quantity);

    if (!Number.isInteger(cartItemId) || cartItemId < 1) {
      return res.status(400).json({ success: false, message: "Invalid cart item id" });
    }

    if (!Number.isInteger(quantity) || quantity < 1) {
      return res.status(400).json({ success: false, message: "Quantity cannot be less than 1" });
    }

    const result = await query(
      `UPDATE cart_items
       SET quantity = ?, updated_at = CURRENT_TIMESTAMP
       WHERE id = ? AND user_id = ?`,
      [quantity, cartItemId, req.user.id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ success: false, message: "Cart item not found" });
    }

    const cart = await getCart(req.user.id);
    res.json({ success: true, message: "Cart updated", cart });
  } catch (err) {
    next(err);
  }
});

router.delete("/remove/:id", authMiddleware, async (req, res, next) => {
  try {
    const cartItemId = Number(req.params.id);
    if (!Number.isInteger(cartItemId) || cartItemId < 1) {
      return res.status(400).json({ success: false, message: "Invalid cart item id" });
    }

    const result = await query(
      "DELETE FROM cart_items WHERE id = ? AND user_id = ?",
      [cartItemId, req.user.id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ success: false, message: "Cart item not found" });
    }

    const cart = await getCart(req.user.id);
    res.json({ success: true, message: "Cart item removed", cart });
  } catch (err) {
    next(err);
  }
});

router.delete("/clear", authMiddleware, async (req, res, next) => {
  try {
    await query("DELETE FROM cart_items WHERE user_id = ?", [req.user.id]);
    res.json({
      success: true,
      message: "Cart cleared",
      cart: { items: [], total: 0 },
    });
  } catch (err) {
    next(err);
  }
});

module.exports = router;

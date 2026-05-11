const express = require("express");
const { query } = require("../db");

const router = express.Router();

router.get("/", async (req, res, next) => {
  try {
    const products = await query(
      `SELECT id, name, price, image_url, category, description, stock, created_at
       FROM products
       ORDER BY id ASC`
    );

    res.json({ success: true, products });
  } catch (err) {
    next(err);
  }
});

router.get("/:id", async (req, res, next) => {
  try {
    const productId = Number(req.params.id);
    if (!Number.isInteger(productId) || productId < 1) {
      return res.status(400).json({ success: false, message: "Invalid product id" });
    }

    const products = await query(
      `SELECT id, name, price, image_url, category, description, stock, created_at
       FROM products
       WHERE id = ?`,
      [productId]
    );

    if (!products[0]) {
      return res.status(404).json({ success: false, message: "Product not found" });
    }

    res.json({ success: true, product: products[0] });
  } catch (err) {
    next(err);
  }
});

module.exports = router;

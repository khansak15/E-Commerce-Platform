const express = require("express");
const { query } = require("../db");

const router = express.Router();

function isValidEmail(email) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}

router.post("/", async (req, res, next) => {
  try {
    const name = String(req.body.name || "").trim();
    const email = String(req.body.email || "").trim().toLowerCase();
    const message = String(req.body.message || "").trim();

    if (!name || !isValidEmail(email) || !message) {
      return res.status(400).json({
        success: false,
        message: "Name, valid email, and message are required",
      });
    }

    const result = await query(
      "INSERT INTO contact_messages (name, email, message) VALUES (?, ?, ?)",
      [name, email, message]
    );

    res.status(201).json({
      success: true,
      message: "Message submitted successfully",
      contact_message_id: result.insertId,
    });
  } catch (err) {
    next(err);
  }
});

module.exports = router;

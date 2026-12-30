import express from "express";
import protect from "../middlewares/auth.js";
import { askAI } from "../controllers/ai.controller.js";

const router = express.Router();

// POST /api/ai/ask
// Protected route: User must be logged in to ask AI about their data
router.post("/ask", protect, askAI);

// Debug route (Optional)
router.post("/debug", protect, async (req, res) => {
  res.json({ 
    message: "AI Route is protected and working", 
    user: req.user.email,
    model: "gemini-3.6-flash"
  });
});

export default router;
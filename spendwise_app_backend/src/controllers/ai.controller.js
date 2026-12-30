import Transaction from "../models/Transaction.js";
import Category from "../models/Category.js";
import { GoogleGenAI } from "@google/genai";
import ApiError from "../utils/ApiError.js";
import asyncHandler from "../utils/asyncHandler.js";
import mongoose from "mongoose";

// Initialize Gemini AI
const ai = new GoogleGenAI({ apiKey: process.env.GEMINI_API_KEY || "missing" });

// Helper: Get financial context based on date range
const getFinancialContext = async (userId, dateRange) => {
  const userIdObj = new mongoose.Types.ObjectId(userId);

  // Build date filter
  let dateFilter = {};
  if (dateRange && dateRange.from && dateRange.to) {
    dateFilter = {
      $gte: new Date(dateRange.from),
      $lte: new Date(dateRange.to),
    };
  } else {
    // Default to last 30 days if no range provided
    const thirtyDaysAgo = new Date();
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);
    dateFilter = { $gte: thirtyDaysAgo };
  }

  // 1. Get Totals (Income & Expense)
  const totals = await Transaction.aggregate([
    {
      $match: {
        userId: userIdObj,
        date: dateFilter,
      },
    },
    {
      $group: {
        _id: "$type",
        total: { $sum: "$amount" },
      },
    },
  ]);

  // 2. Get Top Expense Categories
  const topCategories = await Transaction.aggregate([
    {
      $match: {
        userId: userIdObj,
        type: "expense",
        date: dateFilter,
      },
    },
    {
      $lookup: {
        from: "categories",
        localField: "categoryId",
        foreignField: "_id",
        as: "categoryInfo",
      },
    },
    { $unwind: "$categoryInfo" },
    {
      $group: {
        _id: "$categoryInfo.name",
        total: { $sum: "$amount" },
        color: { $first: "$categoryInfo.color" },
      },
    },
    { $sort: { total: -1 } },
    { $limit: 5 },
  ]);

  // 3. Get Recent Transactions (last 5)
  const recent = await Transaction.find({ userId: userIdObj })
    .sort({ date: -1 })
    .limit(5)
    .populate("categoryId", "name type");

  return {
    income: totals.find((t) => t._id === "income")?.total || 0,
    expense: totals.find((t) => t._id === "expense")?.total || 0,
    topCategories,
    recentTransactions: recent.map((t) => ({
      date: t.date,
      category: t.categoryId?.name,
      amount: t.amount,
      type: t.type,
    })),
    dateRange: dateRange,
  };
};

// Main AI Controller Function
export const askAI = asyncHandler(async (req, res) => {
  if (!process.env.GEMINI_API_KEY) {
    throw new ApiError(500, "AI Key not configured on server");
  }

  const { question, dateRange } = req.body;
  if (!question) {
    throw new ApiError(400, "Question is required");
  }

  // 1. Get User Context (Securely fetched from DB with date range)
  const context = await getFinancialContext(req.user._id, dateRange);

  // 2. Build the Prompt for Gemini
  const dateRangeInfo = context.dateRange 
    ? `Data is filtered from ${context.dateRange.from} to ${context.dateRange.to}` 
    : "Data is from the last 30 days (default)";

  const prompt = `
    You are a helpful financial assistant. 
    Here is the user's financial data:
    ${dateRangeInfo}
    
    - Total Income: ${context.income}
    - Total Expense: ${context.expense}
    - Top Spending Categories: ${JSON.stringify(context.topCategories)}
    - Recent Transactions: ${JSON.stringify(context.recentTransactions)}

    User Question: "${question}"

    Instructions:
    1. Answer based on the data provided above.
    2. If the data is insufficient to answer, say "I don't have enough transaction data for that yet."
    3. Be concise, helpful, and professional.
    4. Currency is PKR unless specified otherwise.
    5. Do not reveal raw JSON data to the user, just give advice.
    6. Mention the date range you analyzed in your answer.
  `;

  // 3. Call Gemini API
  const response = await ai.models.generateContent({
    model: "gemini-3.6-flash", 
    contents: prompt,
  });

  res.json({
    answer: response.text || "No answer generated",
  });
});
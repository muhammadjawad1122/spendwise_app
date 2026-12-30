import User from "../models/User.js";
import ApiError from "../utils/ApiError.js";
import ApiResponse from "../utils/ApiResponse.js";
import asyncHandler from "../utils/asyncHandler.js";

const publicUser = (user) => ({
  _id: user._id,
  name: user.name,
  email: user.email,
  currency: user.currency,
});

// PATCH /api/users/me   body: { currency?, name? }
export const updateMe = asyncHandler(async (req, res) => {
  const { currency, name } = req.body;

  if (currency === undefined && name === undefined) {
    throw new ApiError(400, "Please provide currency or name");
  }

  const user = await User.findById(req.user._id);
  if (!user) throw new ApiError(404, "User not found");

  if (currency !== undefined) {
    // keep a small whitelist (add more if you want)
    const allowed = ["PKR", "USD", "EUR", "GBP", "INR", "AED", "SAR", "TRY", "CNY"];
    if (!allowed.includes(currency)) {
      throw new ApiError(400, "Unsupported currency");
    }
    user.currency = currency;
  }

  if (name !== undefined) {
    const trimmed = String(name).trim();
    if (trimmed.length < 2 || trimmed.length > 50) {
      throw new ApiError(400, "Name must be between 2 and 50 characters");
    }
    user.name = trimmed;
  }

  await user.save();

  res
    .status(200)
    .json(new ApiResponse(200, { user: publicUser(user) }, "Profile updated"));
});

// PATCH /api/users/me/password   body: { currentPassword, newPassword }
export const changePassword = asyncHandler(async (req, res) => {
  const { currentPassword, newPassword } = req.body;

  if (!currentPassword || !newPassword) {
    throw new ApiError(400, "Please provide currentPassword and newPassword");
  }
  if (String(newPassword).length < 6) {
    throw new ApiError(400, "New password must be at least 6 characters");
  }

  const user = await User.findById(req.user._id).select("+password");
  if (!user) throw new ApiError(404, "User not found");

  const isCorrect = await user.comparePassword(currentPassword);
  if (!isCorrect) {
    // 400 (not 401) so the client does not treat it as an expired session
    throw new ApiError(400, "Current password is incorrect");
  }

  user.password = newPassword; // hashed by the pre-save hook in User.js
  await user.save();

  res.status(200).json(new ApiResponse(200, null, "Password changed"));
});
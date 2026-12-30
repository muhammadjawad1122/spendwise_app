import ApiError from "../utils/ApiError.js";

const errorHandler = (err, req, res, next) => {
  let error = err;

  // Convert common library errors into clean 4xx responses
  // (so the mobile app can show a proper message instead of a 500).
  if (!(error instanceof ApiError)) {
    if (err.name === "ValidationError" && err.errors) {
      // Mongoose validation: e.g. invalid email, short password
      const message = Object.values(err.errors)
        .map((e) => e.message)
        .join(", ");
      error = new ApiError(400, message);
    } else if (err.name === "CastError") {
      // e.g. malformed ObjectId in the URL
      error = new ApiError(400, `Invalid ${err.path || "value"}`);
    } else if (err.code === 11000) {
      // duplicate key (unique index)
      error = new ApiError(409, "Duplicate value, this record already exists");
    } else if (err.name === "JsonWebTokenError" || err.name === "TokenExpiredError") {
      error = new ApiError(401, "Not authorized, token invalid");
    } else if (err.type === "entity.parse.failed") {
      error = new ApiError(400, "Invalid JSON in request body");
    } else {
      const statusCode = err.statusCode || 500;
      const message = err.message || "Internal Server Error";
      error = new ApiError(statusCode, message);
    }
  }

  const response = {
    success: false,
    message: error.message,
    ...(process.env.NODE_ENV === "development" && { stack: error.stack }),
  };

  return res.status(error.statusCode).json(response);
};

export default errorHandler;
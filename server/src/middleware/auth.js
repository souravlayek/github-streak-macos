const jwt = require("jsonwebtoken");
const { logger } = require("../utils/logger");

const JWT_SECRET = process.env.JWT_SECRET || "your-secret-key";

/**
 * Authenticate JWT token
 */
function authenticateToken(req, res, next) {
  const authHeader = req.headers["authorization"];
  const token = authHeader && authHeader.split(" ")[1]; // Bearer TOKEN

  if (!token) {
    return res.status(401).json({ error: "Access token required" });
  }

  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    req.user = decoded;
    next();
  } catch (error) {
    logger.error("Token verification failed:", error.message);
    return res.status(403).json({ error: "Invalid or expired token" });
  }
}

/**
 * Generate JWT token for user
 */
function generateToken(userData) {
  const payload = {
    token: userData.token,
    username: userData.username,
    iat: Math.floor(Date.now() / 1000),
    exp: Math.floor(Date.now() / 1000) + 24 * 60 * 60, // 24 hours
  };

  return jwt.sign(payload, JWT_SECRET);
}

/**
 * Optional authentication middleware
 */
function optionalAuth(req, res, next) {
  const authHeader = req.headers["authorization"];
  const token = authHeader && authHeader.split(" ")[1];

  if (token) {
    try {
      const decoded = jwt.verify(token, JWT_SECRET);
      req.user = decoded;
    } catch (error) {
      // Token is invalid, but we continue without authentication
      logger.warn("Invalid token in optional auth:", error.message);
    }
  }

  next();
}

module.exports = {
  authenticateToken,
  generateToken,
  optionalAuth,
};

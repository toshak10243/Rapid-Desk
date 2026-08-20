const jwt = require('jsonwebtoken');

module.exports = (req, res, next) => {
  try {
    const authHeader = req.headers.authorization;

    // 🔒 Check token
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({
        success: false,
        message: 'Unauthorized - Token missing'
      });
    }

    const token = authHeader.split(' ')[1];

    // 🔑 Verify token
    const decoded = jwt.verify(token, process.env.JWT_SECRET);

    // 🔥 attach user
    req.user = decoded;

    next();

  } catch (error) {
    console.error("Auth Error:", error);
    return res.status(401).json({
      success: false,
      message: 'Invalid or expired token'
    });
  }
};
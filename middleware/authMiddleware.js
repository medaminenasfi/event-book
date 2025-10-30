const jwt = require('jsonwebtoken');

function authenticateJWT(req, res, next) {
  const auth = req.headers.authorization;
  if (!auth) return res.status(401).json({ message: 'missing token' });

  const parts = auth.split(' ');
  if (parts.length !== 2) return res.status(401).json({ message: 'invalid auth header' });

  const token = parts[1];
  try {
    const payload = jwt.verify(token, process.env.JWT_SECRET);
    req.user = { id: payload.userId };
    next();
  } catch (err) {
    res.status(401).json({ message: 'invalid token' });
  }
}

module.exports = { authenticateJWT };

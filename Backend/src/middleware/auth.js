const jwt = require('jsonwebtoken');
const db = require('../config/db');
const env = require('../config/env');

async function requireAuth(req, res, next) {
  try {
    const header = req.headers.authorization || '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : null;
    if (!token) return res.status(401).json({ message: 'Authentication required.' });

    const payload = jwt.verify(token, env.jwtSecret);
    const [rows] = await db.execute(
      'SELECT id, name, email, role, is_banned FROM app_users WHERE id = ?',
      [payload.sub],
    );
    if (!rows[0] || rows[0].is_banned) {
      return res.status(401).json({ message: 'User is not available.' });
    }
    req.user = rows[0];
    next();
  } catch (error) {
    error.status = 401;
    next(error);
  }
}

function allowRoles(...roles) {
  return (req, res, next) => {
    if (!req.user || !roles.includes(req.user.role)) {
      return res.status(403).json({ message: 'You do not have permission for this action.' });
    }
    next();
  };
}

module.exports = { requireAuth, allowRoles };

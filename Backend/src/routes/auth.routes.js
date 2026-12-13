const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../config/db');
const env = require('../config/env');
const { requireAuth } = require('../middleware/auth');
const asyncHandler = require('../utils/asyncHandler');

const router = express.Router();
const roles = ['Student', 'Club', 'Professor', 'Admin', 'Alumni', 'Industry'];

function createToken(user) {
  return jwt.sign({ role: user.role }, env.jwtSecret, {
    subject: user.id,
    expiresIn: env.jwtExpiresIn,
  });
}

router.post('/register', asyncHandler(async (req, res) => {
  const { name, email, password, role = 'Student' } = req.body;
  if (!name || !email || !password) {
    return res.status(400).json({ message: 'Name, email, and password are required.' });
  }
  if (!roles.includes(role)) return res.status(400).json({ message: 'Invalid role.' });

  const id = `${role.toLowerCase()}-${Date.now()}`;
  const passwordHash = await bcrypt.hash(password, 12);
  await db.execute(
    'INSERT INTO app_users (id, name, email, password_hash, role) VALUES (?, ?, ?, ?, ?)',
    [id, name.trim(), email.trim().toLowerCase(), passwordHash, role],
  );
  const user = { id, name: name.trim(), email: email.trim().toLowerCase(), role };
  res.status(201).json({ user, token: createToken(user) });
}));

router.post('/login', asyncHandler(async (req, res) => {
  const { email, password } = req.body;
  const [rows] = await db.execute('SELECT * FROM app_users WHERE email = ?', [email?.trim().toLowerCase()]);
  const user = rows[0];
  if (!user || !user.password_hash || !(await bcrypt.compare(password || '', user.password_hash))) {
    return res.status(401).json({ message: 'Invalid email or password.' });
  }
  if (user.is_banned) return res.status(403).json({ message: 'This account is banned.' });
  delete user.password_hash;
  res.json({ user, token: createToken(user) });
}));

router.get('/me', requireAuth, (req, res) => res.json({ user: req.user }));

module.exports = router;

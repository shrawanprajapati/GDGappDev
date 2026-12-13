const express = require('express');
const db = require('../config/db');
const { requireAuth, allowRoles } = require('../middleware/auth');
const asyncHandler = require('../utils/asyncHandler');

const router = express.Router();

router.get('/', requireAuth, allowRoles('Admin'), asyncHandler(async (req, res) => {
  const [rows] = await db.execute(
    'SELECT id, name, email, role, bio, is_banned, created_at FROM app_users ORDER BY created_at DESC',
  );
  res.json({ users: rows });
}));

router.get('/me/profile', requireAuth, asyncHandler(async (req, res) => {
  const [userRows] = await db.execute(
    'SELECT id, name, email, role, bio, about, github_url, linkedin_url, resume_name, is_banned FROM app_users WHERE id = ?',
    [req.user.id],
  );
  const [skills] = await db.execute(
    'SELECT s.id, s.name FROM skills s JOIN user_skills us ON us.skill_id = s.id WHERE us.user_id = ? ORDER BY s.name',
    [req.user.id],
  );
  const [projects] = await db.execute(
    'SELECT id, title, description, technology, project_url FROM portfolio_projects WHERE user_id = ? ORDER BY sort_order, id',
    [req.user.id],
  );
  res.json({ user: userRows[0], skills, projects });
}));

router.patch('/me', requireAuth, asyncHandler(async (req, res) => {
  const allowed = ['name', 'bio', 'about', 'github_url', 'linkedin_url', 'resume_name'];
  const entries = Object.entries(req.body).filter(([key]) => allowed.includes(key));
  if (!entries.length) return res.status(400).json({ message: 'No profile fields supplied.' });
  const assignments = entries.map(([key]) => `${key} = ?`).join(', ');
  await db.execute(
    `UPDATE app_users SET ${assignments} WHERE id = ?`,
    [...entries.map(([, value]) => value), req.user.id],
  );
  const [rows] = await db.execute(
    'SELECT id, name, email, role, bio, about, github_url, linkedin_url, resume_name FROM app_users WHERE id = ?',
    [req.user.id],
  );
  res.json({ user: rows[0] });
}));

router.patch('/:id/ban', requireAuth, allowRoles('Admin'), asyncHandler(async (req, res) => {
  await db.execute('UPDATE app_users SET is_banned = ? WHERE id = ?', [Boolean(req.body.banned), req.params.id]);
  res.json({ message: 'User moderation status updated.' });
}));

router.get('/:id', asyncHandler(async (req, res) => {
  const [rows] = await db.execute(
    'SELECT id, name, email, role, bio, about, github_url, linkedin_url, resume_name, is_banned FROM app_users WHERE id = ?',
    [req.params.id],
  );
  if (!rows[0]) return res.status(404).json({ message: 'User not found.' });
  res.json({ user: rows[0] });
}));

module.exports = router;

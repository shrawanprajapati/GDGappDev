const express = require('express');
const db = require('../config/db');
const { requireAuth } = require('../middleware/auth');
const asyncHandler = require('../utils/asyncHandler');

const router = express.Router();
router.use(requireAuth);

router.get('/', asyncHandler(async (req, res) => {
  const [rows] = await db.execute(
    'SELECT * FROM reminders WHERE user_id = ? ORDER BY is_done, due_at, created_at DESC',
    [req.user.id],
  );
  res.json({ reminders: rows });
}));

router.post('/', asyncHandler(async (req, res) => {
  const { title, detail = null, kind = 'Personal', dueAt = null } = req.body;
  if (!title) return res.status(400).json({ message: 'Reminder title is required.' });
  const [result] = await db.execute(
    'INSERT INTO reminders (user_id, title, detail, kind, due_at) VALUES (?, ?, ?, ?, ?)',
    [req.user.id, title, detail, kind, dueAt],
  );
  res.status(201).json({ id: result.insertId, message: 'Reminder created.' });
}));

router.patch('/:id', asyncHandler(async (req, res) => {
  await db.execute(
    'UPDATE reminders SET is_done = COALESCE(?, is_done), title = COALESCE(?, title), detail = COALESCE(?, detail), due_at = COALESCE(?, due_at) WHERE id = ? AND user_id = ?',
    [req.body.isDone, req.body.title, req.body.detail, req.body.dueAt, req.params.id, req.user.id],
  );
  res.json({ message: 'Reminder updated.' });
}));

module.exports = router;

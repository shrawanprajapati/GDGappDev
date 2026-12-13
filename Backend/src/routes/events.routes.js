const express = require('express');
const db = require('../config/db');
const { requireAuth, allowRoles } = require('../middleware/auth');
const asyncHandler = require('../utils/asyncHandler');

const router = express.Router();

router.get('/', asyncHandler(async (req, res) => {
  const [events] = await db.execute(
    `SELECT e.*, u.name AS organizer_name FROM events e
     JOIN app_users u ON u.id = e.organizer_user_id
     WHERE e.status = 'Published' ORDER BY e.starts_at`,
  );
  res.json({ events });
}));

router.post('/', requireAuth, allowRoles('Club', 'Professor', 'Admin'), asyncHandler(async (req, res) => {
  const { id, title, description = null, venue = null, startsAt, endsAt = null, status = 'Draft' } = req.body;
  if (!id || !title || !startsAt) return res.status(400).json({ message: 'id, title, and startsAt are required.' });
  await db.execute(
    'INSERT INTO events (id, title, description, organizer_user_id, venue, starts_at, ends_at, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    [id, title, description, req.user.id, venue, startsAt, endsAt, status],
  );
  res.status(201).json({ id, message: 'Event created.' });
}));

router.post('/:id/register', requireAuth, asyncHandler(async (req, res) => {
  await db.execute('INSERT INTO event_registrations (event_id, user_id) VALUES (?, ?)', [req.params.id, req.user.id]);
  res.status(201).json({ message: 'Registered for event.' });
}));

module.exports = router;

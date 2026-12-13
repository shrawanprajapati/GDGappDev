const express = require('express');
const db = require('../config/db');
const { requireAuth, allowRoles } = require('../middleware/auth');
const asyncHandler = require('../utils/asyncHandler');

const router = express.Router();
router.use(requireAuth);

router.get('/', asyncHandler(async (req, res) => {
  const [teams] = await db.execute(
    `SELECT t.* FROM teams t JOIN team_members tm ON tm.team_id = t.id
     WHERE tm.user_id = ? ORDER BY t.created_at DESC`,
    [req.user.id],
  );
  res.json({ teams });
}));

router.post('/', allowRoles('Student'), asyncHandler(async (req, res) => {
  const { id, name } = req.body;
  if (!id || !name) return res.status(400).json({ message: 'Team id and name are required.' });
  const connection = await db.getConnection();
  try {
    await connection.beginTransaction();
    await connection.execute('INSERT INTO teams (id, name, created_by_user_id) VALUES (?, ?, ?)', [id, name, req.user.id]);
    await connection.execute('INSERT INTO team_members (team_id, user_id, membership_role) VALUES (?, ?, ?)', [id, req.user.id, 'Lead']);
    await connection.commit();
    res.status(201).json({ id, name });
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally { connection.release(); }
}));

router.get('/:id/members', asyncHandler(async (req, res) => {
  const [members] = await db.execute(
    `SELECT u.id, u.name, u.email, u.role, u.bio, tm.membership_role
     FROM team_members tm JOIN app_users u ON u.id = tm.user_id WHERE tm.team_id = ?`,
    [req.params.id],
  );
  res.json({ members });
}));

router.post('/:id/members', allowRoles('Student'), asyncHandler(async (req, res) => {
  if (!req.body.userId) return res.status(400).json({ message: 'userId is required.' });
  await db.execute(
    'INSERT INTO team_members (team_id, user_id, membership_role) VALUES (?, ?, ?)',
    [req.params.id, req.body.userId, req.body.membershipRole || 'Member'],
  );
  res.status(201).json({ message: 'Team member added.' });
}));

module.exports = router;

const express = require('express');
const db = require('../config/db');
const { requireAuth, allowRoles } = require('../middleware/auth');
const asyncHandler = require('../utils/asyncHandler');

const router = express.Router();
router.use(requireAuth, allowRoles('Admin'));

router.get('/reports', asyncHandler(async (req, res) => {
  const [reports] = await db.execute(
    `SELECT r.*, u.name AS reporter_name FROM content_reports r
     JOIN app_users u ON u.id = r.reporter_user_id ORDER BY r.created_at DESC`,
  );
  res.json({ reports });
}));

router.post('/reports/:id/action', asyncHandler(async (req, res) => {
  const { action, note = null } = req.body;
  if (!['Approve', 'Reject', 'Ban', 'Delete'].includes(action)) return res.status(400).json({ message: 'Invalid moderation action.' });
  const connection = await db.getConnection();
  try {
    await connection.beginTransaction();
    await connection.execute('INSERT INTO moderation_actions (report_id, admin_user_id, action, note) VALUES (?, ?, ?, ?)', [req.params.id, req.user.id, action, note]);
    await connection.execute('UPDATE content_reports SET status = ? WHERE id = ?', [action === 'Approve' ? 'Approved' : 'Rejected', req.params.id]);
    await connection.commit();
    res.json({ message: 'Moderation action saved.' });
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally { connection.release(); }
}));

module.exports = router;

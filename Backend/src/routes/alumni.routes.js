const express = require('express');
const db = require('../config/db');
const { requireAuth, allowRoles } = require('../middleware/auth');
const asyncHandler = require('../utils/asyncHandler');

const router = express.Router();

router.get('/jobs', asyncHandler(async (req, res) => {
  const [jobs] = await db.execute(
    `SELECT j.*, u.name AS posted_by_name FROM alumni_jobs j
     JOIN app_users u ON u.id = j.posted_by_user_id ORDER BY j.created_at DESC`,
  );
  res.json({ jobs });
}));

router.post('/jobs', requireAuth, allowRoles('Alumni'), asyncHandler(async (req, res) => {
  const { title, company, applyLink, description = null } = req.body;
  if (!title || !company || !applyLink) return res.status(400).json({ message: 'Title, company, and applyLink are required.' });
  const [result] = await db.execute(
    'INSERT INTO alumni_jobs (posted_by_user_id, title, company, apply_link, description) VALUES (?, ?, ?, ?, ?)',
    [req.user.id, title, company, applyLink, description],
  );
  res.status(201).json({ id: result.insertId, message: 'Job posted.' });
}));

router.get('/mentorship', requireAuth, asyncHandler(async (req, res) => {
  const column = req.user.role === 'Professor' ? 'professor_user_id' : 'alumni_user_id';
  const [requests] = await db.execute(
    `SELECT m.*, u.name AS student_name, u.email AS student_email, u.bio AS student_bio
     FROM mentorship_requests m JOIN app_users u ON u.id = m.student_user_id
     WHERE m.${column} = ? ORDER BY m.created_at DESC`,
    [req.user.id],
  );
  res.json({ requests });
}));

router.post('/mentorship', requireAuth, allowRoles('Student'), asyncHandler(async (req, res) => {
  const { alumniUserId = null, professorUserId = null, message = null } = req.body;
  if ((alumniUserId && professorUserId) || (!alumniUserId && !professorUserId)) {
    return res.status(400).json({ message: 'Choose one mentorship recipient.' });
  }
  await db.execute(
    'INSERT INTO mentorship_requests (student_user_id, alumni_user_id, professor_user_id, message) VALUES (?, ?, ?, ?)',
    [req.user.id, alumniUserId, professorUserId, message],
  );
  res.status(201).json({ message: 'Mentorship request sent.' });
}));

router.patch('/mentorship/:id', requireAuth, asyncHandler(async (req, res) => {
  if (!['Accepted', 'Declined'].includes(req.body.status)) return res.status(400).json({ message: 'Invalid mentorship status.' });
  await db.execute(
    `UPDATE mentorship_requests SET status = ? WHERE id = ? AND (alumni_user_id = ? OR professor_user_id = ?)`,
    [req.body.status, req.params.id, req.user.id, req.user.id],
  );
  res.json({ message: 'Mentorship request updated.' });
}));

module.exports = router;

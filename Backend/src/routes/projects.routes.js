const express = require('express');
const db = require('../config/db');
const { requireAuth, allowRoles } = require('../middleware/auth');
const asyncHandler = require('../utils/asyncHandler');

const router = express.Router();

router.get('/', asyncHandler(async (req, res) => {
  const filters = [];
  const values = [];
  if (req.query.status) { filters.push('p.status = ?'); values.push(req.query.status); }
  if (req.query.domain) { filters.push('p.domain = ?'); values.push(req.query.domain); }
  const where = filters.length ? `WHERE ${filters.join(' AND ')}` : '';
  const [projects] = await db.execute(
    `SELECT p.*, u.name AS posted_by_name
     FROM projects p JOIN app_users u ON u.id = p.posted_by_user_id
     ${where} ORDER BY p.created_at DESC`,
    values,
  );
  res.json({ projects });
}));

router.get('/:id', asyncHandler(async (req, res) => {
  const [rows] = await db.execute(
    `SELECT p.*, u.name AS posted_by_name
     FROM projects p JOIN app_users u ON u.id = p.posted_by_user_id WHERE p.id = ?`,
    [req.params.id],
  );
  if (!rows[0]) return res.status(404).json({ message: 'Project not found.' });
  const [skills] = await db.execute(
    'SELECT s.id, s.name FROM skills s JOIN project_skills ps ON ps.skill_id = s.id WHERE ps.project_id = ?',
    [req.params.id],
  );
  res.json({ project: { ...rows[0], skills } });
}));

router.post('/', requireAuth, allowRoles('Industry', 'Professor', 'Club'), asyncHandler(async (req, res) => {
  const { id, title, description, status = 'Open', domain, budgetAmount, budgetCurrency = 'INR', compensationLabel, timeline, expectedDeliverables, skillIds = [] } = req.body;
  if (!id || !title) return res.status(400).json({ message: 'Project id and title are required.' });
  const connection = await db.getConnection();
  try {
    await connection.beginTransaction();
    await connection.execute(
      `INSERT INTO projects
       (id, title, description, posted_by_user_id, status, domain, budget_amount, budget_currency, compensation_label, timeline, expected_deliverables)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [id, title, description || null, req.user.id, status, domain || null, budgetAmount || null, budgetCurrency, compensationLabel || null, timeline || null, expectedDeliverables || null],
    );
    for (const skillId of skillIds) {
      await connection.execute('INSERT INTO project_skills (project_id, skill_id) VALUES (?, ?)', [id, skillId]);
    }
    await connection.commit();
    res.status(201).json({ message: 'Project created.', id });
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
}));

router.post('/:id/applications', requireAuth, allowRoles('Student'), asyncHandler(async (req, res) => {
  const { teamId = null, coverNote = null } = req.body;
  await db.execute(
    'INSERT INTO applications (project_id, applicant_user_id, team_id, cover_note) VALUES (?, ?, ?, ?)',
    [req.params.id, req.user.id, teamId, coverNote],
  );
  res.status(201).json({ message: 'Application submitted.' });
}));

router.get('/:id/applications', requireAuth, asyncHandler(async (req, res) => {
  const [rows] = await db.execute(
    `SELECT a.*, u.name, u.email, u.bio, u.github_url, u.linkedin_url
     FROM applications a JOIN app_users u ON u.id = a.applicant_user_id
     WHERE a.project_id = ? ORDER BY a.applied_at DESC`,
    [req.params.id],
  );
  res.json({ applications: rows });
}));

router.patch('/applications/:applicationId', requireAuth, allowRoles('Industry', 'Professor', 'Club'), asyncHandler(async (req, res) => {
  const allowed = ['Applied', 'Shortlisted', 'Accepted', 'Declined'];
  if (!allowed.includes(req.body.status)) return res.status(400).json({ message: 'Invalid application status.' });
  await db.execute('UPDATE applications SET status = ? WHERE id = ?', [req.body.status, req.params.applicationId]);
  res.json({ message: 'Application status updated.' });
}));

module.exports = router;

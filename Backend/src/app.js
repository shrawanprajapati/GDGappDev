const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const env = require('./config/env');
const db = require('./config/db');
const { notFound, errorHandler } = require('./middleware/errors');
const authRoutes = require('./routes/auth.routes');
const usersRoutes = require('./routes/users.routes');
const projectsRoutes = require('./routes/projects.routes');
const teamsRoutes = require('./routes/teams.routes');
const remindersRoutes = require('./routes/reminders.routes');
const notificationsRoutes = require('./routes/notifications.routes');
const eventsRoutes = require('./routes/events.routes');
const alumniRoutes = require('./routes/alumni.routes');
const adminRoutes = require('./routes/admin.routes');

const app = express();
app.use(helmet());
app.use(cors({ origin: env.clientOrigin === '*' ? true : env.clientOrigin }));
app.use(express.json({ limit: '1mb' }));
app.use(morgan(env.nodeEnv === 'production' ? 'combined' : 'dev'));

app.get('/api/health', async (req, res, next) => {
  try {
    await db.query('SELECT 1');
    res.json({ status: 'ok', service: 'uniloop-api', database: 'connected' });
  } catch (error) { next(error); }
});

app.use('/api/auth', authRoutes);
app.use('/api/users', usersRoutes);
app.use('/api/projects', projectsRoutes);
app.use('/api/teams', teamsRoutes);
app.use('/api/reminders', remindersRoutes);
app.use('/api/notifications', notificationsRoutes);
app.use('/api/events', eventsRoutes);
app.use('/api/alumni', alumniRoutes);
app.use('/api/admin', adminRoutes);

app.use(notFound);
app.use(errorHandler);

module.exports = app;

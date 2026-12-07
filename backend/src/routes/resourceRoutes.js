import { Router } from 'express';
import { requireAuth } from '../middleware/authMiddleware.js';
import { datastore } from '../data/datastore.js';

export const resourceRouter = Router();

resourceRouter.get('/resources', (req, res) => {
  const { category } = req.query;
  const resources =
    category && category !== 'All'
      ? datastore.state.resources.filter((r) => r.category === category)
      : datastore.state.resources;
  res.json({ resources });
});

resourceRouter.get('/announcements', (_req, res) => {
  res.json({ announcements: datastore.state.departmentAnnouncements });
});

resourceRouter.get('/notifications', requireAuth, (req, res) => {
  const items = datastore.state.notifications.filter(
    (n) => !n.targetStudentId || n.targetStudentId === req.user.studentId
  );
  res.json({ notifications: items });
});

resourceRouter.patch('/notifications/:id/read', requireAuth, (req, res) => {
  const notif = datastore.state.notifications.find(
    (n) => n.id === req.params.id
  );
  if (!notif) return res.status(404).json({ error: 'Notification not found.' });
  notif.isRead = true;
  datastore.persist();
  return res.json({ notification: notif });
});

resourceRouter.patch('/notifications/read-all', requireAuth, (req, res) => {
  for (const n of datastore.state.notifications) {
    if (!n.targetStudentId || n.targetStudentId === req.user.studentId) {
      n.isRead = true;
    }
  }
  datastore.persist();
  return res.json({ markedAllRead: true });
});

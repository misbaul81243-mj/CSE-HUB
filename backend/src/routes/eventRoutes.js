import { Router } from 'express';
import { requireAuth } from '../middleware/authMiddleware.js';
import { hasClubPermission } from '../middleware/rbacMiddleware.js';
import { datastore } from '../data/datastore.js';

export const eventRouter = Router();

/**
 * GET /api/events
 */
eventRouter.get('/', (req, res) => {
  const { clubId, category, status } = req.query;
  let items = [...datastore.state.events];
  if (clubId) items = items.filter((e) => e.clubId === clubId);
  if (category && category !== 'All') {
    items = items.filter((e) => e.category === category);
  }
  if (status === 'upcoming') items = items.filter((e) => !e.isPast);
  if (status === 'past') items = items.filter((e) => e.isPast);
  res.json({ events: items });
});

/**
 * POST /api/events
 * Create a new club contest, workshop, or event (club-isolated RBAC).
 */
eventRouter.post('/', requireAuth, async (req, res, next) => {
  try {
    const {
      clubId,
      title,
      category = 'Competition',
      description,
      date,
      time = '03:00 PM - 06:00 PM',
      venue,
      registrationDeadline = 'TBA',
      participantLimit = 100,
      isWorkshop = false,
      highlights = [],
    } = req.body || {};

    if (!clubId || !title || !description || !date || !venue) {
      return res.status(400).json({
        error: 'clubId, title, description, date, and venue are required.',
      });
    }

    const perm =
      category === 'Competition' || category === 'Olympiad'
        ? 'contestManagement'
        : isWorkshop
          ? 'classWorkshopManagement'
          : 'eventManagement';

    if (!hasClubPermission(req.user, clubId, perm)) {
      return res.status(403).json({
        error: `Club Isolation Guard: Missing ${perm} permission for ${clubId}.`,
      });
    }

    const club = datastore.state.clubs.find((c) => c.id === clubId);
    if (!club) return res.status(404).json({ error: 'Club not found.' });

    const event = {
      id: `evt_${Date.now()}`,
      clubId: club.id,
      organizedBy: club.name,
      title: title.trim(),
      category,
      description: description.trim(),
      date: date.trim(),
      time: time.trim(),
      venue: venue.trim(),
      registrationDeadline: registrationDeadline.trim(),
      participantLimit: Number(participantLimit) || 100,
      registeredCount: 0,
      isFeatured: true,
      isWorkshop: Boolean(isWorkshop),
      isPast: false,
      highlights: Array.isArray(highlights) ? highlights : [],
    };
    datastore.state.events.unshift(event);
    datastore.persist();

    await datastore.recordAudit({
      actor: req.user,
      action: `Created ${event.category}`,
      clubId: club.id,
      clubName: club.name,
      newValue: event.title,
    });

    return res.status(201).json({ event });
  } catch (err) {
    return next(err);
  }
});

/**
 * POST /api/events/:eventId/register
 */
eventRouter.post('/:eventId/register', requireAuth, async (req, res, next) => {
  try {
    const event = datastore.state.events.find((e) => e.id === req.params.eventId);
    if (!event) return res.status(404).json({ error: 'Event not found.' });
    if (event.isPast) {
      return res.status(400).json({ error: 'Cannot register for a past event.' });
    }
    if (event.registeredCount >= event.participantLimit) {
      return res.status(409).json({ error: 'Event registration is full.' });
    }

    const exists = datastore.state.eventRegistrations.some(
      (r) => r.eventId === event.id && r.studentId === req.user.studentId
    );
    if (exists) {
      return res
        .status(409)
        .json({ error: 'You are already registered for this event.' });
    }

    const registration = {
      id: `ereg_${Date.now()}`,
      eventId: event.id,
      studentId: req.user.studentId,
      studentName: req.user.name,
      teamOrNote: (req.body?.teamOrNote || '').trim(),
      registeredAt: new Date().toISOString(),
    };
    datastore.state.eventRegistrations.unshift(registration);
    event.registeredCount += 1;
    datastore.persist();

    await datastore.addNotification({
      targetStudentId: req.user.studentId,
      title: `Seat Confirmed: ${event.title}`,
      body: `Registered for ${event.date} at ${event.venue}.`,
      kind: 'event',
      targetEventId: event.id,
    });

    return res.status(201).json({ registration, event });
  } catch (err) {
    return next(err);
  }
});

/**
 * DELETE /api/events/:eventId/register
 */
eventRouter.delete('/:eventId/register', requireAuth, (req, res) => {
  const event = datastore.state.events.find((e) => e.id === req.params.eventId);
  if (!event) return res.status(404).json({ error: 'Event not found.' });

  const idx = datastore.state.eventRegistrations.findIndex(
    (r) => r.eventId === event.id && r.studentId === req.user.studentId
  );
  if (idx === -1) {
    return res.status(404).json({ error: 'Registration not found.' });
  }

  datastore.state.eventRegistrations.splice(idx, 1);
  event.registeredCount = Math.max(0, event.registeredCount - 1);
  datastore.persist();

  return res.json({ cancelled: true, event });
});

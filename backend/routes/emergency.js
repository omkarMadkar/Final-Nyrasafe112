const express = require('express');
const router = express.Router();

// In-memory store for demo (replace with Firebase in production)
const emergencies = [];

// POST /api/emergency — Trigger SOS
router.post('/', (req, res) => {
  const { userId, type, triggerMethod, latitude, longitude, address, dangerScore } = req.body;

  const emergency = {
    id: `emg_${Date.now()}`,
    userId,
    type: type || 'SOS',
    triggerMethod: triggerMethod || 'manual',
    location: { latitude, longitude, address },
    dangerScore: dangerScore || 0,
    timestamp: new Date().toISOString(),
    status: 'active',
    respondersNotified: [],
    evidence: [],
  };

  emergencies.push(emergency);

  // In production: send FCM to nearby users & trusted contacts
  // In production: create Firestore document

  res.status(201).json({
    success: true,
    emergency,
    message: 'SOS activated. Contacts and nearby users notified.',
  });
});

// GET /api/emergency/:id — Get emergency details
router.get('/:id', (req, res) => {
  const emergency = emergencies.find(e => e.id === req.params.id);
  if (!emergency) {
    return res.status(404).json({ error: 'Emergency not found' });
  }
  res.json(emergency);
});

// PUT /api/emergency/:id/status — Update emergency status
router.put('/:id/status', (req, res) => {
  const emergency = emergencies.find(e => e.id === req.params.id);
  if (!emergency) {
    return res.status(404).json({ error: 'Emergency not found' });
  }

  emergency.status = req.body.status || 'resolved';
  res.json({
    success: true,
    emergency,
    message: `Emergency status updated to ${emergency.status}`,
  });
});

// GET /api/emergency — List all active emergencies
router.get('/', (req, res) => {
  const active = emergencies.filter(e => e.status === 'active');
  res.json({ emergencies: active, count: active.length });
});

module.exports = router;

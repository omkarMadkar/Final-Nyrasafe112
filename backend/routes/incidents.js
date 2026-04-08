const express = require('express');
const router = express.Router();

// Demo incident data
const incidents = [
  {
    id: 'inc_001',
    reporterId: 'user_002',
    type: 'harassment',
    severity: 'critical',
    location: { latitude: 23.7535, longitude: 90.3866 },
    description: 'Multiple women reported verbal harassment near the tea stall.',
    address: 'Mirpur Road, near City College',
    verifiedBy: ['user_003', 'user_004'],
    verificationCount: 2,
    timestamp: new Date(Date.now() - 12 * 60000).toISOString(),
    active: true,
  },
  {
    id: 'inc_002',
    reporterId: 'user_005',
    type: 'suspicious',
    severity: 'high',
    location: { latitude: 23.7938, longitude: 90.4010 },
    description: 'A man has been following women near the bus stop.',
    address: 'Banani Bus Stop',
    verifiedBy: ['user_006'],
    verificationCount: 1,
    timestamp: new Date(Date.now() - 25 * 60000).toISOString(),
    active: true,
  },
];

// POST /api/incidents — Report a new incident
router.post('/', (req, res) => {
  const { reporterId, type, severity, latitude, longitude, description, address } = req.body;

  const incident = {
    id: `inc_${Date.now()}`,
    reporterId,
    type,
    severity: severity || 'medium',
    location: { latitude, longitude },
    description,
    address,
    verifiedBy: [],
    verificationCount: 0,
    timestamp: new Date().toISOString(),
    active: true,
  };

  incidents.push(incident);
  res.status(201).json({ success: true, incident });
});

// GET /api/incidents — List incidents (with optional proximity filter)
router.get('/', (req, res) => {
  const { lat, lng, radius } = req.query;

  let filtered = incidents.filter(i => i.active);

  if (lat && lng && radius) {
    const userLat = parseFloat(lat);
    const userLng = parseFloat(lng);
    const maxRadius = parseFloat(radius); // in km

    filtered = filtered.filter(i => {
      const dist = haversineDistance(userLat, userLng, i.location.latitude, i.location.longitude);
      return dist <= maxRadius;
    });
  }

  res.json({ incidents: filtered, count: filtered.length });
});

// PUT /api/incidents/:id/verify — Verify an incident
router.put('/:id/verify', (req, res) => {
  const incident = incidents.find(i => i.id === req.params.id);
  if (!incident) {
    return res.status(404).json({ error: 'Incident not found' });
  }

  const { userId } = req.body;
  if (!incident.verifiedBy.includes(userId)) {
    incident.verifiedBy.push(userId);
    incident.verificationCount++;
  }

  res.json({ success: true, incident });
});

// Haversine distance in km
function haversineDistance(lat1, lon1, lat2, lon2) {
  const R = 6371;
  const dLat = toRad(lat2 - lat1);
  const dLon = toRad(lon2 - lon1);
  const a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) *
    Math.sin(dLon / 2) * Math.sin(dLon / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return R * c;
}

function toRad(deg) { return deg * Math.PI / 180; }

module.exports = router;

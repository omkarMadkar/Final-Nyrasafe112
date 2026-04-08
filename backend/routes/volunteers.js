const express = require('express');
const router = express.Router();

const volunteers = [];

// POST /api/volunteers — Register as volunteer
router.post('/', (req, res) => {
  const { uid, name, latitude, longitude, responseRadius } = req.body;
  const volunteer = {
    uid,
    name,
    location: { latitude, longitude },
    available: true,
    responseRadius: responseRadius || 2, // km
    responseHistory: [],
    registeredAt: new Date().toISOString(),
  };
  volunteers.push(volunteer);
  res.status(201).json({ success: true, volunteer });
});

// GET /api/volunteers/nearby — Find nearby available volunteers
router.get('/nearby', (req, res) => {
  const { lat, lng, radius } = req.query;
  
  if (!lat || !lng) {
    return res.status(400).json({ error: 'lat and lng are required' });
  }

  const userLat = parseFloat(lat);
  const userLng = parseFloat(lng);
  const maxRadius = parseFloat(radius) || 5; // default 5km

  const nearby = volunteers
    .filter(v => v.available)
    .map(v => ({
      ...v,
      distance: haversineDistance(userLat, userLng, v.location.latitude, v.location.longitude),
    }))
    .filter(v => v.distance <= maxRadius)
    .sort((a, b) => a.distance - b.distance);

  res.json({ volunteers: nearby, count: nearby.length });
});

// PUT /api/volunteers/:uid/availability — Toggle availability
router.put('/:uid/availability', (req, res) => {
  const volunteer = volunteers.find(v => v.uid === req.params.uid);
  if (!volunteer) {
    return res.status(404).json({ error: 'Volunteer not found' });
  }

  volunteer.available = req.body.available !== undefined ? req.body.available : !volunteer.available;
  res.json({ success: true, volunteer });
});

// PUT /api/volunteers/:uid/location — Update volunteer location
router.put('/:uid/location', (req, res) => {
  const volunteer = volunteers.find(v => v.uid === req.params.uid);
  if (!volunteer) {
    return res.status(404).json({ error: 'Volunteer not found' });
  }

  volunteer.location = {
    latitude: req.body.latitude,
    longitude: req.body.longitude,
  };
  res.json({ success: true, volunteer });
});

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

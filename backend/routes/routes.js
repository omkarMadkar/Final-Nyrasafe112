const express = require('express');
const router = express.Router();

// Demo route data
const routes = [
  {
    id: 'route_001',
    userId: 'user_001',
    name: 'Home to Work',
    origin: { address: 'Dhanmondi 15', lat: 23.7465, lng: 90.3780 },
    destination: { address: 'Motijheel', lat: 23.7330, lng: 90.4193 },
    safetyRating: 4.5,
    lastUsed: new Date().toISOString(),
    useCount: 42,
    incidents: [],
  },
  {
    id: 'route_002',
    userId: 'user_001',
    name: 'Home to University',
    origin: { address: 'Dhanmondi 15', lat: 23.7465, lng: 90.3780 },
    destination: { address: 'Gulshan 2', lat: 23.7950, lng: 90.4142 },
    safetyRating: 4.5,
    lastUsed: new Date().toISOString(),
    useCount: 28,
    incidents: [],
  },
];

// GET /api/routes — Get user's saved routes
router.get('/', (req, res) => {
  const { userId } = req.query;
  const userRoutes = userId ? routes.filter(r => r.userId === userId) : routes;
  res.json({ routes: userRoutes, count: userRoutes.length });
});

// POST /api/routes — Save a new route
router.post('/', (req, res) => {
  const { userId, name, origin, destination } = req.body;
  const route = {
    id: `route_${Date.now()}`,
    userId,
    name,
    origin,
    destination,
    safetyRating: calculateSafetyRating(origin, destination),
    lastUsed: new Date().toISOString(),
    useCount: 1,
    incidents: [],
  };
  routes.push(route);
  res.status(201).json({ success: true, route });
});

// GET /api/routes/safe — Get safe route recommendation
router.get('/safe', (req, res) => {
  const { originLat, originLng, destLat, destLng } = req.query;
  
  // Demo: return a safe route with safety-scored segments
  const safeRoute = {
    segments: [
      { lat: parseFloat(originLat), lng: parseFloat(originLng), safety: 'green' },
      { lat: (parseFloat(originLat) + parseFloat(destLat)) / 2, lng: (parseFloat(originLng) + parseFloat(destLng)) / 2, safety: 'amber' },
      { lat: parseFloat(destLat), lng: parseFloat(destLng), safety: 'green' },
    ],
    overallSafety: 4.2,
    estimatedTime: '25 min',
    avoidedZones: ['Mirpur Road Construction', 'Banani Bus Stop (suspicious activity)'],
    nearbyPoliceStations: [
      { name: 'Dhanmondi Police Station', distance: '0.8 km' },
    ],
    nearbyHospitals: [
      { name: 'Labaid Hospital', distance: '1.2 km' },
    ],
  };

  res.json({ success: true, safeRoute });
});

function calculateSafetyRating(origin, destination) {
  // Placeholder safety scoring
  return (3.5 + Math.random() * 1.5).toFixed(1);
}

module.exports = router;

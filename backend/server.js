require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const http = require('http');
const { Server } = require('socket.io');

const emergencyRoutes = require('./routes/emergency');
const incidentRoutes = require('./routes/incidents');
const userRoutes = require('./routes/users');
const routeRoutes = require('./routes/routes');
const volunteerRoutes = require('./routes/volunteers');

const app = express();
const server = http.createServer(app);
const io = new Server(server, {
  cors: { origin: '*', methods: ['GET', 'POST'] },
});

// Middleware
app.use(helmet());
app.use(cors());
app.use(express.json());

// Health check
app.get('/', (req, res) => {
  res.json({
    name: 'Smart Invisible Shield API',
    version: '1.0.0',
    status: 'operational',
    timestamp: new Date().toISOString(),
  });
});

app.get('/health', (req, res) => {
  res.json({ status: 'healthy' });
});

// API Routes
app.use('/api/emergency', emergencyRoutes);
app.use('/api/incidents', incidentRoutes);
app.use('/api/users', userRoutes);
app.use('/api/routes', routeRoutes);
app.use('/api/volunteers', volunteerRoutes);

// WebSocket for real-time events
io.on('connection', (socket) => {
  console.log(`Client connected: ${socket.id}`);

  // Join user's room for targeted notifications
  socket.on('join-user-room', (userId) => {
    socket.join(`user-${userId}`);
    console.log(`User ${userId} joined their room`);
  });

  // Join geographic area room for proximity alerts
  socket.on('join-area', (areaId) => {
    socket.join(`area-${areaId}`);
  });

  // SOS broadcast to nearby users
  socket.on('sos-broadcast', (data) => {
    const { latitude, longitude, userId, dangerScore } = data;
    // Broadcast to all users in the geographic area
    const areaId = getAreaId(latitude, longitude);
    io.to(`area-${areaId}`).emit('sos-alert', {
      userId,
      latitude,
      longitude,
      dangerScore,
      timestamp: new Date().toISOString(),
    });
    console.log(`SOS broadcast from ${userId} at ${latitude}, ${longitude}`);
  });

  // Location updates for live tracking
  socket.on('location-update', (data) => {
    const { userId, latitude, longitude } = data;
    io.to(`user-${userId}-contacts`).emit('tracked-location', {
      userId,
      latitude,
      longitude,
      timestamp: new Date().toISOString(),
    });
  });

  socket.on('disconnect', () => {
    console.log(`Client disconnected: ${socket.id}`);
  });
});

// Simple geohash-like area ID
function getAreaId(lat, lng) {
  return `${Math.floor(lat * 100)}_${Math.floor(lng * 100)}`;
}

// Error handling
app.use((err, req, res, next) => {
  console.error('Server error:', err);
  res.status(500).json({ error: 'Internal server error' });
});

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
  console.log(`Smart Invisible Shield API running on port ${PORT}`);
  console.log(`WebSocket server ready`);
});

module.exports = { app, io };

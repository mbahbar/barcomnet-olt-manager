const express = require('express');
const cors = require('cors');
const http = require('http');
const { Server } = require('socket.io');
require('dotenv').config();

const app = express();
const server = http.createServer(app);
const io = new Server(server, {
  cors: {
    origin: '*',
  }
});

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Socket.io for Realtime Notifications
io.on('connection', (socket) => {
  console.log(`User connected: ${socket.id}`);
  
  socket.on('disconnect', () => {
    console.log(`User disconnected: ${socket.id}`);
  });
});

const oltRoutes = require('./routes/oltRoutes');

// Pass IO instance to req so routes can use it
app.use((req, res, next) => {
  req.io = io;
  next();
});

// Register Routes
app.use('/api/olt', oltRoutes);

// Routes Placeholder
app.get('/api/health', (req, res) => {
  res.json({ status: 'OK', message: 'BARCOMNET NMS Backend is running' });
});

// Error handling middleware
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ error: 'Terjadi kesalahan pada server' });
});

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
  console.log(`[Server] BARCOMNET OLT Management running on port ${PORT}`);
});

module.exports = { app, server, io };

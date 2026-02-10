const express = require('express');
const app = express();
const http = require('http');
const server = http.createServer(app);
const { Server } = require("socket.io");
const mongoose = require('mongoose');

// DATABASE
const MONGO_URI = process.env.MONGO_URI || 'mongodb://mongo:27017/chat-app';
mongoose.connect(MONGO_URI)
  .then(() => console.log('✅ MongoDB Conectat!'))
  .catch(err => {}); // Ignoram erorile de DB pt a nu bloca serverul

const MessageSchema = new mongoose.Schema({
  room: String, user: String, text: String, time: String, timestamp: { type: Date, default: Date.now }
});
const Message = mongoose.model('Message', MessageSchema);

// SOCKET
const io = new Server(server, {
  cors: { origin: "*", methods: ["GET", "POST"] },
  transports: ['polling']
});

app.use(express.static('public'));
app.get('/', (req, res) => { const { v4: uuidV4 } = require('uuid'); res.redirect(`/${uuidV4()}`); });
app.get('/:room', (req, res) => { res.sendFile(__dirname + '/public/index.html'); });

io.on('connection', socket => {
  socket.on('join-room', async (roomId, userId, userName) => {
    socket.join(roomId);

    // Trimitem istoric
    try {
      const history = await Message.find({ room: roomId }).sort({ timestamp: 1 }).limit(50);
      socket.emit('load-history', history);
    } catch (e) {}
    
    // Anuntam intrarea
    socket.to(roomId).emit('user-connected', userId, userName);

    socket.on('message', async (msgData) => {
      const fullMsg = { ...msgData, user: userName, room: roomId };
      new Message(fullMsg).save().catch(e => {});
      io.to(roomId).emit('create-message', fullMsg);
    });

    socket.on('disconnect', () => {
      socket.to(roomId).emit('user-disconnected', userId);
    });
  });
});

server.listen(3000, () => console.log('🚀 Server OK 3000'));
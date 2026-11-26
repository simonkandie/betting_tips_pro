const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
require('dotenv').config();

const tipsRoutes = require('./routes/tips');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(helmet());
app.use(cors());
app.use(express.json());

app.get('/', (req, res) => {
  res.json({
    message: 'Betting Tips Pro API',
    status: 'running'
  });
});

app.get('/api/health', (req, res) => {
  res.json({
    status: 'ok',
    service: 'Betting Tips Pro API',
    database: 'supabase'
  });
});

app.use('/api/tips', tipsRoutes);

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Betting Tips API running on port ${PORT}`);
});

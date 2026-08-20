/**
 * Main Express App Configuration
 */

const express = require('express');
const cors = require('cors');
const multer = require('multer');
const path = require('path');

// 🔹 ROUTES
const authRoutes = require('./routes/authRoutes');
const categoryRoutes = require('./routes/categoryRoutes');
const ticketRoutes = require('./routes/ticketRoutes');
const hodRoutes = require('./routes/hodRoutes');
const adminRoutes = require('./routes/adminRoutes');
const superAdminRoutes = require('./routes/superAdminRoutes'); // 🔥 Super Admin Routes

const app = express();

// 🔹 MIDDLEWARE
app.use(cors());

app.use(express.json({
  limit: '1gb'
}));

app.use(express.urlencoded({
  extended: true,
  limit: '1gb'
}));

app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// 🔹 API ROUTES
app.use('/api/auth', authRoutes);
app.use('/api/categories', categoryRoutes);
app.use('/api/tickets', ticketRoutes);
app.use('/api/hod', hodRoutes);
app.use('/api/admin', adminRoutes);
app.use('/api/super-admin', superAdminRoutes); // 🔥 Super Admin

// 🔹 MULTER ERROR HANDLER
app.use((err, req, res, next) => {

  if (err instanceof multer.MulterError) {

    if (err.code === 'LIMIT_FILE_SIZE') {

      return res.status(400).json({
        success: false,
        message: 'Image size is more than 10MB. Please upload a smaller image.'
      });

    }

    return res.status(400).json({
      success: false,
      message: err.message
    });

  }

  next(err);

});

// 🔹 TEST ROUTE
app.get('/', (req, res) => {
  res.send('Rapid Desk API Running...');
});

module.exports = app;
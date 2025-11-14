const express = require('express');
const router = express.Router();
const db = require('../db');
const jwt = require('jsonwebtoken');
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const { generatePdfFromPosterData } = require('../services/pdfGenerator');
const cloudinary = require('cloudinary').v2;
const { CloudinaryStorage } = require('multer-storage-cloudinary');

cloudinary.config({
  cloud_name: process.env.CLOUDINARY_CLOUD_NAME,
  api_key: process.env.CLOUDINARY_API_KEY,
  api_secret: process.env.CLOUDINARY_API_SECRET,
});

const storage = new CloudinaryStorage({
  cloudinary: cloudinary,
  params: {
    folder: 'posters',
    format: async (req, file) => 'png', // supports promises as well
    public_id: (req, file) => `${Date.now()}-${file.originalname}`,
  },
});

const upload = multer({ storage: storage });

function authMiddleware(req, res, next) {
  const auth = req.headers['authorization'];
  if (!auth) return res.status(401).json({ message: 'Missing auth' });
  const parts = auth.split(' ');
  if (parts.length !== 2) return res.status(401).json({ message: 'Invalid auth' });
  const token = parts[1];
  try {
    const payload = jwt.verify(token, JWT_SECRET);
    req.user = payload;
    next();
  } catch (err) {
    return res.status(401).json({ message: 'Invalid token' });
  }
}

// POST /events -> create event (protected)
router.post('/', authMiddleware, async (req, res) => {
  const { event_name, date, time, location, poster_data } = req.body;
  try {
    const result = await db.query(
      'INSERT INTO events (user_id, event_name, date, time, location, poster_data, created_at) VALUES ($1,$2,$3,$4,$5,$6,NOW()) RETURNING id',
      [req.user.userId, event_name, date, time, location, poster_data]
    );
    res.status(201).json({ id: result.rows[0].id });
  } catch (err) {
    console.error('Create event', err);
    res.status(500).json({ message: 'Server error' });
  }
});

// GET /events/:id -> public poster retrieval
router.get('/:id', async (req, res) => {
  const id = req.params.id;
  try {
    const result = await db.query('SELECT id, user_id, event_name, date, time, location, poster_data, created_at FROM events WHERE id = $1', [id]);
    if (result.rowCount === 0) return res.status(404).json({ message: 'Not found' });
    res.json(result.rows[0]);
  } catch (err) {
    console.error('Get event', err);
    res.status(500).json({ message: 'Server error' });
  }
});

// POST /events/upload -> upload image/logo to Cloudinary
router.post('/upload', upload.single('file'), (req, res) => {
  if (!req.file) return res.status(400).json({ message: 'No file uploaded' });
  // The secure_url is the public URL of the uploaded image.
  res.json({ url: req.file.path });
});

// GET /events/:id/download/pdf -> Download poster as PDF
router.get('/:id/download/pdf', async (req, res) => {
  const id = req.params.id;
  try {
    const result = await db.query('SELECT poster_data FROM events WHERE id = $1', [id]);
    if (result.rowCount === 0) return res.status(404).json({ message: 'Not found' });

    const posterData = result.rows[0].poster_data;
    if (!posterData) return res.status(400).json({ message: 'No poster data available for this event.' });

    const pdfBuffer = await generatePdfFromPosterData(posterData);

    res.set({
      'Content-Type': 'application/pdf',
      'Content-Length': pdfBuffer.length,
      'Content-Disposition': `attachment; filename="poster-${id}.pdf"`,
    });
    res.send(pdfBuffer);

  } catch (err) {
    console.error('PDF generation error', err);
    res.status(500).json({ message: 'Failed to generate PDF.' });
  }
});

module.exports = router;
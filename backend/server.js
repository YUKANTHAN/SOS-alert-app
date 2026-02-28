const express = require('express');
const cors = require('cors');
const sqlite3 = require('sqlite3').verbose();
const path = require('path');

const app = express();
const PORT = 3000;

// Initialize Database
const DB_PATH = path.join(__dirname, 'database.db');
const db = new sqlite3.Database(DB_PATH, (err) => {
    if (err) {
        console.error('Error opening database:', err.message);
    } else {
        console.log('Connected to the SQLite database.');
        initializeTables();
    }
});

function initializeTables() {
    db.run(`CREATE TABLE IF NOT EXISTS locations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT,
        latitude REAL,
        longitude REAL,
        timestamp TEXT
    )`);

    db.run(`CREATE TABLE IF NOT EXISTS sos_alerts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT,
        latitude REAL,
        longitude REAL,
        message TEXT,
        timestamp TEXT
    )`);

    db.run(`CREATE TABLE IF NOT EXISTS incidents (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT,
        latitude REAL,
        longitude REAL,
        type TEXT,
        description TEXT,
        timestamp TEXT
    )`);

    db.run(`CREATE TABLE IF NOT EXISTS evidence (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sosId INTEGER,
        userId TEXT,
        type TEXT,
        fileUrl TEXT,
        timestamp TEXT
    )`);
}

app.use(express.json());
app.use(cors({ origin: '*' }));
app.use(express.static(path.join(__dirname, 'public')));

// --- INCIDENTS ENDPOINTS ---
app.post('/api/incidents', (req, res) => {
    const { userId, latitude, longitude, type, description } = req.body;
    const timestamp = new Date().toISOString();
    const sql = `INSERT INTO incidents (userId, latitude, longitude, type, description, timestamp) VALUES (?, ?, ?, ?, ?, ?)`;
    db.run(sql, [userId || 'anonymous', latitude, longitude, type, description, timestamp], function (err) {
        if (err) return res.status(500).send(err.message);
        res.status(200).json({ id: this.lastID });
    });
});

app.get('/api/incidents', (req, res) => {
    db.all(`SELECT * FROM incidents ORDER BY timestamp DESC`, [], (err, rows) => {
        if (err) return res.status(500).send(err.message);
        res.json(rows);
    });
});

// --- EVIDENCE ENDPOINTS ---
app.post('/api/evidence', (req, res) => {
    const { sosId, userId, type, fileUrl } = req.body;
    const timestamp = new Date().toISOString();
    const sql = `INSERT INTO evidence (sosId, userId, type, fileUrl, timestamp) VALUES (?, ?, ?, ?, ?)`;
    db.run(sql, [sosId, userId || 'anonymous', type, fileUrl, timestamp], function (err) {
        if (err) return res.status(500).send(err.message);
        res.status(200).json({ id: this.lastID });
    });
});

app.get('/api/evidence/:userId', (req, res) => {
    const sql = `SELECT * FROM evidence WHERE userId = ? ORDER BY timestamp DESC`;
    db.all(sql, [req.params.userId], (err, rows) => {
        if (err) return res.status(500).send(err.message);
        res.json(rows);
    });
});


// Endpoint to receive location data
app.post('/location', (req, res) => {
    const { userId, latitude, longitude } = req.body;

    if (!latitude || !longitude) {
        return res.status(400).send('Latitude and Longitude are required.');
    }

    const timestamp = new Date().toISOString();
    const sql = `INSERT INTO locations (userId, latitude, longitude, timestamp) VALUES (?, ?, ?, ?)`;

    db.run(sql, [userId || 'anonymous', latitude, longitude, timestamp], function (err) {
        if (err) {
            console.error(err.message);
            return res.status(500).send('Database error logging location.');
        }
        console.log(`[Location] User: ${userId}, Lat: ${latitude}, Lng: ${longitude}`);
        res.status(200).send('Location received successfully!');
    });
});

// Endpoint to retrieve all stored locations
app.get('/locations', (req, res) => {
    const sql = `SELECT * FROM locations ORDER BY timestamp DESC LIMIT 100`;
    db.all(sql, [], (err, rows) => {
        if (err) {
            console.error(err.message);
            return res.status(500).send('Database error fetching locations.');
        }
        res.json(rows);
    });
});

// Endpoint to handle SOS alerts
app.post('/api/sos', (req, res) => {
    const { userId, latitude, longitude, message } = req.body;

    const timestamp = new Date().toISOString();
    const sql = `INSERT INTO sos_alerts (userId, latitude, longitude, message, timestamp) VALUES (?, ?, ?, ?, ?)`;
    const msg = message || 'SOS Alert!';

    db.run(sql, [userId || 'anonymous', latitude, longitude, msg, timestamp], function (err) {
        if (err) {
            console.error(err.message);
            return res.status(500).send('Database error logging SOS.');
        }
        console.log('!!! SOS RECEIVED !!!');
        console.log(`  User: ${userId}`);
        console.log(`  Location: ${latitude}, ${longitude}`);

        res.status(200).json({ status: 'SOS received', message: 'Emergency contacts notified (simulated).' });
    });
});

// Endpoint to retrieve all SOS alerts
app.get('/api/sos_alerts', (req, res) => {
    const sql = `SELECT * FROM sos_alerts ORDER BY timestamp DESC`;
    db.all(sql, [], (err, rows) => {
        if (err) {
            console.error(err.message);
            return res.status(500).send('Database error fetching SOS alerts.');
        }
        res.json(rows);
    });
});

app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});
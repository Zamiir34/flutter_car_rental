const express = require('express');
const dotenv = require('dotenv');
const cors = require('cors');
const connectDB = require('./config/database');
const errorHandler = require('./middleware/errorHandler');

// Load environment variables
dotenv.config();
// Note: Adjusted path assuming running from root or check relative path

// Connect to database
connectDB();

const app = express();

// Middleware
app.use(express.json());
app.use(cors({
    origin: process.env.CORS_ORIGIN || '*'
}));

// Route files
const auth = require('./routes/authRoutes');
const users = require('./routes/userRoutes');
const cars = require('./routes/carRoutes');
const bookings = require('./routes/bookingRoutes');
const reportRoutes = require('./routes/reportRoutes');

// Mount routers
app.use('/api/auth', auth);
app.use('/api/users', users);
app.use('/api/cars', cars);
app.use('/api/bookings', bookings);
app.use('/api/reports', reportRoutes);

// Basic route
app.get('/', (req, res) => {
    res.send('Car Rental API is running');
});

// Error Handler (must be last middleware)
app.use(errorHandler);

const PORT = process.env.PORT || 5000;

const server = app.listen(PORT, () => {
    console.log(`🚀 Server running in ${process.env.NODE_ENV} mode on port ${PORT}`);
});

// Handle unhandled promise rejections
process.on('unhandledRejection', (err, promise) => {
    console.log(`Error: ${err.message}`);
    // Close server & exit process
    server.close(() => process.exit(1));
});

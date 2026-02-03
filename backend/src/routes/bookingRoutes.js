const express = require('express');
const {
    createBooking,
    getMyBookings,
    getAllBookings,
    updateBookingStatus,
    cancelBooking,
} = require('../controllers/bookingController');
const { protect, authorize } = require('../middleware/auth');
const { validateBooking } = require('../middleware/validation');

const router = express.Router();

router.use(protect);

router.post('/', validateBooking, createBooking);
router.get('/my-bookings', getMyBookings);
router.delete('/:id', cancelBooking);

// Admin routes
router.get('/', authorize('admin'), getAllBookings);
router.put('/:id', authorize('admin'), updateBookingStatus);

module.exports = router;

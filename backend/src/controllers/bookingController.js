const Booking = require('../models/Booking');
const Car = require('../models/Car');

/**
 * @desc    Create new booking
 * @route   POST /api/bookings
 * @access  Private
 */
exports.createBooking = async (req, res, next) => {
    try {
        const { carId, startDate, endDate, totalPrice } = req.body;

        // Check if car exists
        const car = await Car.findById(carId);
        if (!car) {
            return res.status(404).json({
                success: false,
                message: 'Car not found',
            });
        }

        // Check for blocking bookings
        const existingBooking = await Booking.findOne({
            carId,
            bookingStatus: { $ne: 'cancelled' },
            $or: [
                { startDate: { $lt: endDate }, endDate: { $gt: startDate } }, // Overlaps
            ],
        });

        if (existingBooking) {
            return res.status(400).json({
                success: false,
                message: 'Car is already booked for these dates',
            });
        }

        const booking = await Booking.create({
            userId: req.user.id,
            carId,
            startDate,
            endDate,
            totalPrice,
        });

        res.status(201).json({
            success: true,
            data: booking,
        });
    } catch (error) {
        next(error);
    }
};

/**
 * @desc    Get user bookings
 * @route   GET /api/bookings/my-bookings
 * @access  Private
 */
exports.getMyBookings = async (req, res, next) => {
    try {
        const bookings = await Booking.find({ userId: req.user.id })
            .populate('carId', 'carName carType pricePerDay imageUrl')
            .sort('-createdAt');

        res.status(200).json({
            success: true,
            count: bookings.length,
            data: bookings,
        });
    } catch (error) {
        next(error);
    }
};

/**
 * @desc    Get all bookings (Admin)
 * @route   GET /api/bookings
 * @access  Private/Admin
 */
exports.getAllBookings = async (req, res, next) => {
    try {
        const bookings = await Booking.find()
            .populate('userId', 'name email')
            .populate('carId', 'carName carType pricePerDay')
            .sort('-createdAt');

        res.status(200).json({
            success: true,
            count: bookings.length,
            data: bookings,
        });
    } catch (error) {
        next(error);
    }
};

/**
 * @desc    Update booking status (Admin)
 * @route   PUT /api/bookings/:id
 * @access  Private/Admin
 */
exports.updateBookingStatus = async (req, res, next) => {
    try {
        const { status } = req.body; // approved, rejected, completed, cancelled

        let booking = await Booking.findById(req.params.id);

        if (!booking) {
            return res.status(404).json({
                success: false,
                message: 'Booking not found',
            });
        }

        booking.bookingStatus = status;
        await booking.save();

        res.status(200).json({
            success: true,
            data: booking,
        });
    } catch (error) {
        next(error);
    }
};

/**
 * @desc    Cancel booking
 * @route   DELETE /api/bookings/:id
 * @access  Private
 */
exports.cancelBooking = async (req, res, next) => {
    try {
        const booking = await Booking.findById(req.params.id);

        if (!booking) {
            return res.status(404).json({
                success: false,
                message: 'Booking not found',
            });
        }

        // Make sure user owns booking or is admin
        if (
            booking.userId.toString() !== req.user.id &&
            req.user.role !== 'admin'
        ) {
            return res.status(401).json({
                success: false,
                message: 'Not authorized to cancel this booking',
            });
        }

        // Optional limitation: Allow cancel only if pending or approved but before start date
        // For now, implementing simple cancel aka set status to cancelled
        // or actually delete it. User requested "Cancel/Delete booking".
        // I'll set status to cancelled to keep history.

        booking.bookingStatus = 'cancelled';
        await booking.save();

        res.status(200).json({
            success: true,
            data: {},
            message: 'Booking cancelled',
        });
    } catch (error) {
        next(error);
    }
};

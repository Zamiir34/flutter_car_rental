const Booking = require('../models/Booking');
const Car = require('../models/Car');
const User = require('../models/User');

/**
 * @desc    Get advanced dashboard stats for reports
 * @route   GET /api/reports/stats
 * @access  Private/Admin
 */
exports.getStats = async (req, res, next) => {
    try {
        // Basic counts
        const totalUsers = await User.countDocuments({ role: 'user' });
        const totalCars = await Car.countDocuments();
        const totalBookings = await Booking.countDocuments();
        const availableCars = await Car.countDocuments({ availability: true });

        // Revenue calculations
        const earnings = await Booking.aggregate([
            { $match: { bookingStatus: { $ne: 'cancelled' } } },
            { $group: { _id: null, total: { $sum: '$totalPrice' } } }
        ]);
        const revenue = earnings.length > 0 ? earnings[0].total : 0;

        // Monthly revenue for trend graph
        const monthlyRevenue = await Booking.aggregate([
            { $match: { bookingStatus: { $ne: 'cancelled' } } },
            {
                $group: {
                    _id: {
                        month: { $month: '$createdAt' },
                        year: { $year: '$createdAt' }
                    },
                    total: { $sum: '$totalPrice' },
                    count: { $sum: 1 }
                }
            },
            { $sort: { '_id.year': 1, '_id.month': 1 } }
        ]);

        // Booking status distribution
        const bookingsByStatus = await Booking.aggregate([
            {
                $group: {
                    _id: '$bookingStatus',
                    count: { $sum: 1 }
                }
            }
        ]);

        // Top performing cars
        const topCars = await Booking.aggregate([
            { $match: { bookingStatus: { $ne: 'cancelled' } } },
            {
                $group: {
                    _id: '$carId',
                    bookings: { $sum: 1 },
                    revenue: { $sum: '$totalPrice' }
                }
            },
            { $sort: { revenue: -1 } },
            { $limit: 5 },
            {
                $lookup: {
                    from: 'cars',
                    localField: '_id',
                    foreignField: '_id',
                    as: 'carDetails'
                }
            },
            { $unwind: '$carDetails' }
        ]);

        // Recent activity
        const recentBookings = await Booking.find()
            .populate('userId', 'name email')
            .populate('carId', 'carName carType')
            .sort('-createdAt')
            .limit(10);

        // Growth metrics (compare with previous period)
        const now = new Date();
        const lastMonth = new Date(now.getFullYear(), now.getMonth() - 1, 1);
        const thisMonth = new Date(now.getFullYear(), now.getMonth(), 1);

        const thisMonthBookings = await Booking.countDocuments({
            createdAt: { $gte: thisMonth }
        });

        const lastMonthBookings = await Booking.countDocuments({
            createdAt: { $gte: lastMonth, $lt: thisMonth }
        });

        const bookingGrowth = lastMonthBookings > 0
            ? ((thisMonthBookings - lastMonthBookings) / lastMonthBookings * 100).toFixed(1)
            : 0;

        // Average booking value
        const avgBookingValue = totalBookings > 0 ? (revenue / totalBookings).toFixed(2) : 0;

        res.status(200).json({
            success: true,
            data: {
                // Overview metrics
                totalUsers,
                totalCars,
                availableCars,
                totalBookings,
                revenue,
                avgBookingValue,
                bookingGrowth,

                // Chart data
                monthlyRevenue,
                bookingsByStatus,
                topCars,

                // Recent activity
                recentBookings
            }
        });
    } catch (error) {
        next(error);
    }
};

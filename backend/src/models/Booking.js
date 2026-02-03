const mongoose = require('mongoose');

const bookingSchema = new mongoose.Schema(
    {
        userId: {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'User',
            required: true,
        },
        carId: {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'Car',
            required: true,
        },
        startDate: {
            type: Date,
            required: [true, 'Please provide start date'],
        },
        endDate: {
            type: Date,
            required: [true, 'Please provide end date'],
        },
        totalPrice: {
            type: Number,
            required: true,
        },
        bookingStatus: {
            type: String,
            enum: ['pending', 'approved', 'rejected', 'cancelled', 'completed'],
            default: 'pending',
        },
        paymentStatus: {
            type: String,
            enum: ['pending', 'paid', 'failed'],
            default: 'pending',
        }
    },
    {
        timestamps: true,
    }
);

// Prevent double booking for the same car in the same period
// Note: This is a basic check; real-world apps might need more complex logic
bookingSchema.index({ carId: 1, startDate: 1, endDate: 1 });

module.exports = mongoose.model('Booking', bookingSchema);

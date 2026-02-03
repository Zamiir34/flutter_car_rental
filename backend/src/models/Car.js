const mongoose = require('mongoose');

const carSchema = new mongoose.Schema(
    {
        carName: {
            type: String,
            required: [true, 'Please provide a car name'],
            trim: true,
        },
        carType: {
            type: String,
            required: [true, 'Please provide a car type'],
            trim: true,
            // Examples: Sedan, SUV, Luxury, Sports
        },
        pricePerDay: {
            type: Number,
            required: [true, 'Please provide price per day'],
            min: [0, 'Price must be positive'],
        },
        availability: {
            type: Boolean,
            default: true,
        },
        description: {
            type: String,
            required: [true, 'Please provide a car description'],
        },
        imageUrl: {
            type: String,
            // Will store URL/path to image. Can be optional initially.
            default: 'default-car.png',
        },
        features: {
            type: [String],
            default: [], // e.g., ['AC', 'GPS', 'Bluetooth']
        }
    },
    {
        timestamps: true,
    }
);

// Add text index for easier searching
carSchema.index({ carName: 'text', carType: 'text', description: 'text' });

module.exports = mongoose.model('Car', carSchema);

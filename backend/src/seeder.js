const mongoose = require('mongoose');
const dotenv = require('dotenv');
const User = require('./models/User');
const Car = require('./models/Car');
const connectDB = require('./config/database');

// Load env vars
dotenv.config();

// Connect to DB
connectDB();

// Users to seed
const users = [
    {
        name: 'Admin User',
        email: 'admin@example.com',
        password: 'password123',
        role: 'admin',
    },
    {
        name: 'Regular User',
        email: 'user@example.com',
        password: 'password123',
        role: 'user',
    },
];

// Cars to seed
const cars = [
    {
        carName: 'Toyota Camry',
        carType: 'Sedan',
        pricePerDay: 50,
        description: 'Reliable and comfortable sedan for city driving.',
        features: ['AC', 'Bluetooth', 'Reverse Camera'],
        imageUrl: 'https://images.unsplash.com/photo-1621007947382-bb3c3968e3bb?auto=format&fit=crop&q=80&w=1000'
    },
    {
        carName: 'Honda CR-V',
        carType: 'SUV',
        pricePerDay: 75,
        description: 'Spacious SUV perfect for family trips.',
        features: ['AC', 'GPS', 'Sunroof', 'All-Wheel Drive'],
        imageUrl: 'https://images.unsplash.com/photo-1568844293986-8d0400bd4745?auto=format&fit=crop&q=80&w=1000'
    },
    {
        carName: 'BMW 3 Series',
        carType: 'Luxury',
        pricePerDay: 120,
        description: 'Experience luxury and performance combined.',
        features: ['AC', 'Leather Seats', 'Premium Audio', 'Sport Mode'],
        imageUrl: 'https://images.unsplash.com/photo-1555215695-3004980adade?auto=format&fit=crop&q=80&w=1000'
    }
];

// Import Data
const importData = async () => {
    try {
        // Clear existing data
        await User.deleteMany();
        await Car.deleteMany();

        console.log('Data Destroyed...');

        // Create users
        await User.create(users);
        // Create cars
        await Car.create(cars);

        console.log('Data Imported!');
        process.exit();
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
};

// Delete Data
const deleteData = async () => {
    try {
        await User.deleteMany();
        await Car.deleteMany();

        console.log('Data Destroyed...');
        process.exit();
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
};

if (process.argv[2] === '-i') {
    importData();
} else if (process.argv[2] === '-d') {
    deleteData();
} else {
    // Default to import
    importData();
}

const Car = require('../models/Car');

/**
 * @desc    Create new car (Admin)
 * @route   POST /api/cars
 * @access  Private/Admin
 */
exports.createCar = async (req, res, next) => {
    try {
        const car = await Car.create(req.body);

        res.status(201).json({
            success: true,
            data: car,
        });
    } catch (error) {
        next(error);
    }
};

/**
 * @desc    Get all cars
 * @route   GET /api/cars
 * @access  Public
 */
exports.getCars = async (req, res, next) => {
    try {
        let query;

        // Copy req.query
        const reqQuery = { ...req.query };

        // Fields to exclude from matching
        const removeFields = ['select', 'sort', 'page', 'limit'];
        removeFields.forEach((param) => delete reqQuery[param]);

        // Create query string for advanced filtering (gt, gte, lt, lte, in)
        let queryStr = JSON.stringify(reqQuery);
        queryStr = queryStr.replace(
            /\b(gt|gte|lt|lte|in)\b/g,
            (match) => `$${match}`
        );

        // Finding resource
        query = Car.find(JSON.parse(queryStr));

        // Select Fields
        if (req.query.select) {
            const fields = req.query.select.split(',').join(' ');
            query = query.select(fields);
        }

        // Sort
        if (req.query.sort) {
            const sortBy = req.query.sort.split(',').join(' ');
            query = query.sort(sortBy);
        } else {
            query = query.sort('-createdAt');
        }

        // Pagination
        const page = parseInt(req.query.page, 10) || 1;
        const limit = parseInt(req.query.limit, 10) || 10;
        const startIndex = (page - 1) * limit;
        const endIndex = page * limit;
        const total = await Car.countDocuments();

        query = query.skip(startIndex).limit(limit);

        // Executing query
        const cars = await query;

        // Pagination result
        const pagination = {};

        if (endIndex < total) {
            pagination.next = {
                page: page + 1,
                limit,
            };
        }

        if (startIndex > 0) {
            pagination.prev = {
                page: page - 1,
                limit,
            };
        }

        res.status(200).json({
            success: true,
            count: cars.length,
            pagination,
            data: cars,
        });
    } catch (error) {
        next(error);
    }
};

/**
 * @desc    Get single car
 * @route   GET /api/cars/:id
 * @access  Public
 */
exports.getCar = async (req, res, next) => {
    try {
        const car = await Car.findById(req.params.id);

        if (!car) {
            return res.status(404).json({
                success: false,
                message: `Car not found with id of ${req.params.id}`,
            });
        }

        res.status(200).json({
            success: true,
            data: car,
        });
    } catch (error) {
        next(error);
    }
};

/**
 * @desc    Update car (Admin)
 * @route   PUT /api/cars/:id
 * @access  Private/Admin
 */
exports.updateCar = async (req, res, next) => {
    try {
        let car = await Car.findById(req.params.id);

        if (!car) {
            return res.status(404).json({
                success: false,
                message: `Car not found with id of ${req.params.id}`,
            });
        }

        car = await Car.findByIdAndUpdate(req.params.id, req.body, {
            new: true,
            runValidators: true,
        });

        res.status(200).json({
            success: true,
            data: car,
        });
    } catch (error) {
        next(error);
    }
};

/**
 * @desc    Delete car (Admin)
 * @route   DELETE /api/cars/:id
 * @access  Private/Admin
 */
exports.deleteCar = async (req, res, next) => {
    try {
        const car = await Car.findById(req.params.id);

        if (!car) {
            return res.status(404).json({
                success: false,
                message: `Car not found with id of ${req.params.id}`,
            });
        }

        await car.deleteOne();

        res.status(200).json({
            success: true,
            data: {},
        });
    } catch (error) {
        next(error);
    }
};

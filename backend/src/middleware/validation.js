const { validationResult, check } = require('express-validator');

// Middleware to handle validation result
const handleValidationErrors = (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
        return res.status(400).json({
            success: false,
            message: errors.array().map((err) => err.msg).join(', '),
        });
    }
    next();
};

// Validation rules for Registration
exports.validateRegister = [
    check('name', 'Name is required').not().isEmpty(),
    check('email', 'Please include a valid email').isEmail(),
    check('password', 'Password must be 6 or more characters').isLength({
        min: 6,
    }),
    handleValidationErrors,
];

// Validation rules for Login
exports.validateLogin = [
    check('email', 'Please include a valid email').isEmail(),
    check('password', 'Password is required').exists(),
    handleValidationErrors,
];

// Validation rules for Car creation/update
exports.validateCar = [
    check('carName', 'Car name is required').not().isEmpty(),
    check('carType', 'Car type is required').not().isEmpty(),
    check('pricePerDay', 'Price per day is required and must be numeric').isNumeric(),
    check('description', 'Description is required').not().isEmpty(),
    handleValidationErrors,
];

// Validation rules for Booking
exports.validateBooking = [
    check('carId', 'Car ID is required').not().isEmpty(),
    check('startDate', 'Start date is required').not().isEmpty(),
    check('endDate', 'End date is required').not().isEmpty(),
    check('totalPrice', 'Total price is required').isNumeric(),
    handleValidationErrors,
];

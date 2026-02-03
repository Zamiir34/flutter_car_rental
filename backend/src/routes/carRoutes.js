const express = require('express');
const {
    createCar,
    getCars,
    getCar,
    updateCar,
    deleteCar,
} = require('../controllers/carController');
const { protect, authorize } = require('../middleware/auth');
const { validateCar } = require('../middleware/validation');

const router = express.Router();

// Public routes
router.route('/').get(getCars);
router.route('/:id').get(getCar);

// Admin only routes
router
    .route('/')
    .post(protect, authorize('admin'), validateCar, createCar);

router
    .route('/:id')
    .put(protect, authorize('admin'), validateCar, updateCar)
    .delete(protect, authorize('admin'), deleteCar);

module.exports = router;

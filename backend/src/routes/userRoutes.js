const express = require('express');
const {
    getUserProfile,
    updateUserProfile,
    getUsers,
    deleteUser,
} = require('../controllers/userController');
const { protect, authorize } = require('../middleware/auth');

const router = express.Router();

// All routes are protected
router.use(protect);

router.route('/profile').get(getUserProfile).put(updateUserProfile);

// Admin only routes
router.route('/').get(authorize('admin'), getUsers);
router.route('/:id').delete(authorize('admin'), deleteUser);

module.exports = router;

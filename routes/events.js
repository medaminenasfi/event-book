const express = require('express');
const router = express.Router();
const { authenticateJWT } = require('../middleware/authMiddleware');
const controller = require('../controllers/eventController');

router.get('/', controller.listEvents);
router.get('/:id', controller.getEvent);
router.post('/', authenticateJWT, controller.createEvent);
router.put('/:id', authenticateJWT, controller.updateEvent);
router.delete('/:id', authenticateJWT, controller.deleteEvent);

module.exports = router;

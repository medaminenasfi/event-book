const express = require('express');
const router = express.Router();
const { authenticateJWT } = require('../middleware/authMiddleware');
const controller = require('../controllers/ticketController');

router.post('/purchase', authenticateJWT, controller.purchaseTicket);
router.post('/quick-purchase', authenticateJWT, controller.quickPurchase);
router.post('/confirm', authenticateJWT, controller.confirmPurchase);
router.get('/', authenticateJWT, controller.listUserTickets);

module.exports = router;

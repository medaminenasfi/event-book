const express = require('express');
const router = express.Router();
const controller = require('../controllers/adminController');

router.get('/stats', controller.stats);
router.get('/users', controller.users);
router.get('/dbcheck', controller.dbcheck);

module.exports = router;

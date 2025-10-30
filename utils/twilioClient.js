const Twilio = require('twilio');

const client = process.env.TWILIO_SID && process.env.TWILIO_AUTH_TOKEN ? new Twilio(process.env.TWILIO_SID, process.env.TWILIO_AUTH_TOKEN) : null;

async function sendSmsOtp(to, body) {
  if (!client) return Promise.reject(new Error('Twilio not configured'));
  const from = process.env.TWILIO_FROM;
  return client.messages.create({ body, from, to });
}

module.exports = { sendSmsOtp };

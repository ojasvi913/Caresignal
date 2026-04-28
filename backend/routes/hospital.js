const express = require("express");
const { findNearestHospital } = require("../services/hospitalService");

const router = express.Router();

router.post("/nearest", async (req, res) => {
  const { latitude, longitude } = req.body;

  if (typeof latitude !== "number" || typeof longitude !== "number") {
    return res.status(400).json({
      error: "Latitude and longitude are required."
    });
  }

  try {
    const hospital = await findNearestHospital({ latitude, longitude });
    return res.json(hospital);
  } catch (error) {
    console.error("Nearest hospital lookup error:", error.message);
    return res.status(500).json({
      error: error.message || "Unable to find a nearby hospital right now."
    });
  }
});

module.exports = router;

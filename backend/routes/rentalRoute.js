/** Express route definitions for rental endpoints.
 * Maps HTTP requests and access checks to the corresponding controllers. */
const express = require("express");
const router = express.Router();
const {
  isAuthenticated,
  isUser,
  isAdmin,
} = require("../middleWare/authMiddleware");
const rentalController = require("../controllers/rentalController");

router.get("/vat-rate", rentalController.getCurrentVatRate);
router.put(
  "/vat-rate",
  isAuthenticated,
  isAdmin,
  rentalController.updateCurrentVatRate,
);
router.get(
  "/eligibility",
  isAuthenticated,
  isUser,
  rentalController.getRentalEligibility,
);
router.post(
  "/rent",
  isAuthenticated,
  isUser,
  rentalController.createRental,
);
router.get(
  "/booked-dates/:licensePlate",
  isAuthenticated,
  rentalController.getBookedDates,
);
router.get("/my-rentals", isAuthenticated, rentalController.getMyRentals);
router.get("/history", isAuthenticated, rentalController.getRentalHistory);
router.get(
  "/requests-for-my-vehicles",
  isAuthenticated,
  rentalController.getRequestsForMyVehicles,
);
router.put(
  "/approve-rental/:rentalId",
  isAuthenticated,
  rentalController.approveRental,
);
router.put(
  "/reject-rental/:rentalId",
  isAuthenticated,
  rentalController.rejectRental,
);
router.put(
  "/cancel-rental/:rentalId",
  isAuthenticated,
  rentalController.cancelRental,
);

router.get(
  "/dashboard-metrics",
  isAuthenticated,
  rentalController.getDashboardMetrics,
);
module.exports = router;

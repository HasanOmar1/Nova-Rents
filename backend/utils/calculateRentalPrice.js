/** Shared rental pricing helper with Admin-configured VAT.
 * Owner-stored daily price is the base amount before VAT.
 * The active rate is loaded from app_settings and cached in memory. */

const {
  DEFAULT_VAT_PERCENT,
  getVatPercentSetting,
  setVatPercentSetting,
} = require("../database/queries/settingsQueries");

const FALLBACK_VAT_RATE = DEFAULT_VAT_PERCENT / 100;

let currentVatRate = FALLBACK_VAT_RATE;
let vatRateLoaded = false;

// Rounds a money amount to two decimal places using cents.
// Accepts value and returns a number rounded to the nearest cent.
const roundMoney = (value) =>
  Math.round((Number(value) + Number.EPSILON) * 100) / 100;

/** Validates a VAT percentage and returns the rounded value, or null if invalid.
 * Accepts vatPercent and returns a number in [0, 100] or null. */
const normalizeVatPercent = (vatPercent) => {
  if (vatPercent === "" || vatPercent === null || vatPercent === undefined) {
    return null;
  }
  const percent = Number(vatPercent);
  if (!Number.isFinite(percent) || percent < 0 || percent > 100) {
    return null;
  }
  return roundMoney(percent);
};

// Returns the current in-memory VAT decimal rate used for new rentals.
// Takes no arguments and returns the active VAT rate.
const getVatRate = () => currentVatRate;

/**
 * Loads the Admin-configured VAT percentage from the database into memory.
 * Takes no arguments and returns a promise for the decimal VAT rate.
 */
const loadVatRateFromDb = async () => {
  try {
    const percent = normalizeVatPercent(await getVatPercentSetting());
    currentVatRate =
      percent === null ? FALLBACK_VAT_RATE : percent / 100;
    vatRateLoaded = true;
    return currentVatRate;
  } catch (error) {
    console.error(
      "Failed to load VAT rate from database:",
      error?.message || error,
      `(using ${(currentVatRate * 100).toFixed(2)}%)`,
    );
    return currentVatRate;
  }
};

/**
 * Saves a validated VAT percentage and updates the in-memory rate.
 * Accepts vatPercent and returns a promise for { vatRate, vatPercent }.
 */
const updateVatRate = async (vatPercent) => {
  const percent = normalizeVatPercent(vatPercent);
  if (percent === null) {
    const error = new Error("VAT percent must be a number between 0 and 100.");
    error.statusCode = 400;
    throw error;
  }

  await setVatPercentSetting(percent);
  currentVatRate = percent / 100;
  vatRateLoaded = true;

  return {
    vatPercent: percent,
    vatRate: currentVatRate,
  };
};

/**
 * Calculates rental subtotal, VAT, and final total from a daily base price.
 * Accepts dailyPrice and days; returns { dailyPrice, days, subtotal, vat, vatRate, total }.
 */
const calculateRentalPrice = (dailyPrice, days) => {
  const vatRate = getVatRate();
  const safeDailyPrice = roundMoney(Number(dailyPrice) || 0);
  const safeDays = Math.max(0, Number(days) || 0);
  const subtotal = roundMoney(safeDailyPrice * safeDays);
  const vat = roundMoney(subtotal * vatRate);
  const total = roundMoney(subtotal + vat);

  return {
    dailyPrice: safeDailyPrice,
    days: safeDays,
    subtotal,
    vat,
    vatRate,
    total,
  };
};

module.exports = {
  FALLBACK_VAT_RATE,
  VAT_RATE: FALLBACK_VAT_RATE,
  roundMoney,
  normalizeVatPercent,
  getVatRate,
  loadVatRateFromDb,
  updateVatRate,
  calculateRentalPrice,
  isVatRateLoaded: () => vatRateLoaded,
};

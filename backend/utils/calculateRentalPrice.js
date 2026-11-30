/** Shared rental pricing helper with Admin-configured VAT.
 * Owner-stored daily price is the base amount before VAT.
 * The VAT percentage is read from MySQL (app_settings) on every use. */

const {
  getVatPercentSetting,
  setVatPercentSetting,
} = require("../database/queries/settingsQueries");

const DEFAULT_VAT_PERCENT = 18;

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

/**
 * Reads the latest VAT from MySQL; uses 18% only when nothing is configured.
 * Takes no arguments and returns a promise for { vatPercent, vatRate }.
 */
const getVatRate = async () => {
  const stored = await getVatPercentSetting();
  const vatPercent =
    stored === null ? DEFAULT_VAT_PERCENT : normalizeVatPercent(stored);
  if (vatPercent === null) {
    throw new Error("Saved vat_percent setting is invalid.");
  }
  return { vatPercent, vatRate: vatPercent / 100 };
};

/**
 * Validates and saves a VAT percentage to MySQL; it applies to the next read.
 * Accepts vatPercent and returns a promise for { vatPercent, vatRate }.
 */
const updateVatRate = async (vatPercent) => {
  const percent = normalizeVatPercent(vatPercent);
  if (percent === null) {
    const error = new Error("VAT percent must be a number between 0 and 100.");
    error.statusCode = 400;
    throw error;
  }
  await setVatPercentSetting(percent);
  return { vatPercent: percent, vatRate: percent / 100 };
};

/**
 * Calculates rental subtotal, VAT, and final total from a daily base price.
 * Accepts dailyPrice, days and vatRate (decimal, e.g. 0.18);
 * returns { dailyPrice, days, subtotal, vat, vatRate, total }.
 */
const calculateRentalPrice = (dailyPrice, days, vatRate) => {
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
  roundMoney,
  normalizeVatPercent,
  getVatRate,
  updateVatRate,
  calculateRentalPrice,
};

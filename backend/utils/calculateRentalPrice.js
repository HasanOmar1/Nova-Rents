/** Shared rental pricing helper with Admin-configured VAT.
 * Owner-stored daily price is the base amount before VAT.
 * The active rate is loaded from backend/config/vatConfig.json. */

const fs = require("fs/promises");
const path = require("path");

const DEFAULT_VAT_PERCENT = 18;
const FALLBACK_VAT_RATE = DEFAULT_VAT_PERCENT / 100;
const VAT_CONFIG_PATH = path.join(__dirname, "../config/vatConfig.json");
const VAT_CONFIG_TEMP_PATH = `${VAT_CONFIG_PATH}.tmp`;

let currentVatRate = FALLBACK_VAT_RATE;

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

/** Reads and validates the VAT percentage from the JSON config file.
 * Takes no arguments and returns a promise for the percentage number. */
const readVatPercentFromFile = async () => {
  const raw = await fs.readFile(VAT_CONFIG_PATH, "utf8");
  const data = JSON.parse(raw);
  const percent = normalizeVatPercent(data?.vatPercent);
  if (percent === null) {
    throw new Error("vatConfig.json contains an invalid vatPercent value.");
  }
  return percent;
};

/** Atomically writes the VAT percentage to the JSON config file.
 * Accepts vatPercent and returns a promise when the write completes. */
const writeVatPercentToFile = async (vatPercent) => {
  const payload = `${JSON.stringify({ vatPercent }, null, 2)}\n`;
  await fs.writeFile(VAT_CONFIG_TEMP_PATH, payload, "utf8");
  await fs.rename(VAT_CONFIG_TEMP_PATH, VAT_CONFIG_PATH);
};

/**
 * Loads the Admin-configured VAT percentage from JSON into memory.
 * Takes no arguments and returns a promise for the decimal VAT rate.
 */
const loadVatRate = async () => {
  try {
    const percent = await readVatPercentFromFile();
    currentVatRate = percent / 100;
    return currentVatRate;
  } catch (error) {
    // Keep the current in-memory rate. Do not overwrite the Admin's saved file.
    console.error(
      "Failed to load VAT rate from vatConfig.json:",
      error?.message || error,
      `(keeping ${(currentVatRate * 100).toFixed(2)}%)`,
    );
    return currentVatRate;
  }
};

/**
 * Saves a validated VAT percentage to JSON, then updates memory.
 * Accepts vatPercent and returns a promise for { vatRate, vatPercent }.
 */
const updateVatRate = async (vatPercent) => {
  const percent = normalizeVatPercent(vatPercent);
  if (percent === null) {
    const error = new Error("VAT percent must be a number between 0 and 100.");
    error.statusCode = 400;
    throw error;
  }

  try {
    await writeVatPercentToFile(percent);
  } catch (error) {
    const writeError = new Error(
      "Failed to save VAT rate. The previous rate is still active.",
    );
    writeError.statusCode = 500;
    writeError.cause = error;
    throw writeError;
  }

  currentVatRate = percent / 100;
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
  VAT_CONFIG_PATH,
  roundMoney,
  normalizeVatPercent,
  getVatRate,
  loadVatRate,
  updateVatRate,
  calculateRentalPrice,
};

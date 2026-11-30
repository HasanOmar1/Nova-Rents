/** Shared rental pricing helper with 18% VAT.
 * Owner-stored daily price is the base amount before VAT. */

const VAT_RATE = 0.18;

// Rounds a money amount to two decimal places using cents.
// Accepts value and returns a number rounded to the nearest cent.
const roundMoney = (value) =>
  Math.round((Number(value) + Number.EPSILON) * 100) / 100;

/**
 * Calculates rental subtotal, VAT, and final total from a daily base price.
 * Accepts dailyPrice and days; returns { dailyPrice, days, subtotal, vat, vatRate, total }.
 */
const calculateRentalPrice = (dailyPrice, days) => {
  const safeDailyPrice = roundMoney(Number(dailyPrice) || 0);
  const safeDays = Math.max(0, Number(days) || 0);
  const subtotal = roundMoney(safeDailyPrice * safeDays);
  const vat = roundMoney(subtotal * VAT_RATE);
  const total = roundMoney(subtotal + vat);

  return {
    dailyPrice: safeDailyPrice,
    days: safeDays,
    subtotal,
    vat,
    vatRate: VAT_RATE,
    total,
  };
};

module.exports = {
  VAT_RATE,
  roundMoney,
  calculateRentalPrice,
};

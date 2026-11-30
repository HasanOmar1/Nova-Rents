/** Database helpers for the Admin VAT setting stored in app_settings.
 * The app_settings table is created by the schema, never at runtime. */
const doQuery = require("../query");

const VAT_PERCENT_KEY = "vat_percent";

/** Reads the saved VAT percentage from app_settings.
 * Takes no arguments and returns a promise for the raw value, or null if unset. */
async function getVatPercentSetting() {
  const rows = await doQuery(
    "SELECT settingValue FROM app_settings WHERE settingKey = ? LIMIT 1",
    [VAT_PERCENT_KEY],
  );
  return rows.length ? rows[0].settingValue : null;
}

/** Inserts or updates only the vat_percent row in app_settings.
 * Accepts vatPercent and returns a promise when the write completes. */
async function setVatPercentSetting(vatPercent) {
  await doQuery(
    `INSERT INTO app_settings (settingKey, settingValue) VALUES (?, ?)
     ON DUPLICATE KEY UPDATE settingValue = VALUES(settingValue)`,
    [VAT_PERCENT_KEY, String(vatPercent)],
  );
}

module.exports = { getVatPercentSetting, setVatPercentSetting };

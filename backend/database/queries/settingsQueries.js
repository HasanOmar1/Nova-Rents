/** Database helpers for persistent application settings.
 * Stores simple key/value configuration such as the Admin VAT percentage. */
const doQuery = require("../query");

const VAT_PERCENT_KEY = "vat_percent";
const DEFAULT_VAT_PERCENT = 18;

/** Ensures the app_settings table and default VAT row exist.
 * Takes no arguments and returns a promise when setup is complete. */
async function ensureAppSettings() {
  await doQuery(`
    CREATE TABLE IF NOT EXISTS app_settings (
      settingKey VARCHAR(64) NOT NULL,
      settingValue VARCHAR(255) NOT NULL,
      updatedAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
      PRIMARY KEY (settingKey)
    )
  `);

  await doQuery(
    `INSERT IGNORE INTO app_settings (settingKey, settingValue) VALUES (?, ?)`,
    [VAT_PERCENT_KEY, String(DEFAULT_VAT_PERCENT)],
  );
}

/** Reads the configured VAT percentage from persistent settings.
 * Takes no arguments and returns a promise for the percentage number. */
async function getVatPercentSetting() {
  await ensureAppSettings();
  const rows = await doQuery(
    `SELECT settingValue FROM app_settings WHERE settingKey = ? LIMIT 1`,
    [VAT_PERCENT_KEY],
  );
  const percent = Number(rows?.[0]?.settingValue);
  if (!Number.isFinite(percent)) return DEFAULT_VAT_PERCENT;
  return percent;
}

/** Persists the Admin-configured VAT percentage.
 * Accepts vatPercent and returns a promise when the write completes. */
async function setVatPercentSetting(vatPercent) {
  await ensureAppSettings();
  await doQuery(
    `
      INSERT INTO app_settings (settingKey, settingValue)
      VALUES (?, ?)
      ON DUPLICATE KEY UPDATE settingValue = VALUES(settingValue)
    `,
    [VAT_PERCENT_KEY, String(vatPercent)],
  );
}

module.exports = {
  VAT_PERCENT_KEY,
  DEFAULT_VAT_PERCENT,
  ensureAppSettings,
  getVatPercentSetting,
  setVatPercentSetting,
};

-- ============================================================================
-- Nova Rents - Israeli car catalog seed (carbrands / carmodels / cartypes)
--
-- Adds 83 brands and up to 733 brand/model pairs commonly registered in Israel,
-- plus the body types the models need (Hatchback, Coupe, Convertible, Wagon, Pickup, Minivan, Van).
--
-- Source of truth: Israeli Ministry of Transport open data (data.gov.il)
--   * degem-rechev-wltp  (resource 142afde2-6228-49f9-8a29-9b6c3a0cbe40)  - commercial model names + body class
--   * vehicle quantities by manufacturer / model / year (resource 5e87a7a1-2f6f-41c1-8aec-7216d52a6cf6)
-- Every model below was matched against kinuy_mishari (commercial model name) in those datasets.
-- Names that could not be verified were NOT included. Hebrew manufacturer strings were mapped
-- to the English brand names already used by the app (upper case, e.g. TOYOTA, HYUNDAI, MAXUS).
--
-- Safety:
--   * Insert-only. No UPDATE / DELETE / TRUNCATE / DROP. Existing rows and IDs are never touched.
--   * Idempotent: every INSERT ... SELECT is guarded by NOT EXISTS, so it can be re-run safely.
--     (Name comparison uses the tables' case-insensitive collation, so 'Kona' == 'KONA'.)
--   * No hard-coded IDs: brand and type IDs are resolved by name at run time.
--   * AUTO_INCREMENT counters are not reset. IDs are assigned by the normal sequence.
--   * Wrapped in one transaction. If any statement fails, run ROLLBACK (the mysql CLI aborts on error
--     in batch mode and the open transaction is discarded when the connection closes).
--
-- Run (example):  mysql -u root Nova_rents < backend/database/seeds/israeli_car_catalog.sql
-- ============================================================================

SET NAMES utf8mb4 COLLATE utf8mb4_general_ci;
START TRANSACTION;

-- 1) Car types (only the ones the catalog uses; SUV and Sedan already exist)
INSERT INTO cartypes (carTypeName)
SELECT t.carTypeName
FROM (
  SELECT 'Convertible' AS carTypeName
  UNION ALL
  SELECT 'Coupe' AS carTypeName
  UNION ALL
  SELECT 'Hatchback' AS carTypeName
  UNION ALL
  SELECT 'Minivan' AS carTypeName
  UNION ALL
  SELECT 'Pickup' AS carTypeName
  UNION ALL
  SELECT 'SUV' AS carTypeName
  UNION ALL
  SELECT 'Sedan' AS carTypeName
  UNION ALL
  SELECT 'Van' AS carTypeName
  UNION ALL
  SELECT 'Wagon' AS carTypeName
) t
WHERE NOT EXISTS (SELECT 1 FROM cartypes c WHERE c.carTypeName = t.carTypeName);

-- 2) Brands
INSERT INTO carbrands (brandName)
SELECT b.brandName
FROM (
  SELECT 'AION' AS brandName
  UNION ALL
  SELECT 'AIWAYS' AS brandName
  UNION ALL
  SELECT 'ALFA ROMEO' AS brandName
  UNION ALL
  SELECT 'ASTON MARTIN' AS brandName
  UNION ALL
  SELECT 'AUDI' AS brandName
  UNION ALL
  SELECT 'AVATR' AS brandName
  UNION ALL
  SELECT 'BAIC' AS brandName
  UNION ALL
  SELECT 'BENTLEY' AS brandName
  UNION ALL
  SELECT 'BMW' AS brandName
  UNION ALL
  SELECT 'BUICK' AS brandName
  UNION ALL
  SELECT 'BYD' AS brandName
  UNION ALL
  SELECT 'CADILLAC' AS brandName
  UNION ALL
  SELECT 'CHERY' AS brandName
  UNION ALL
  SELECT 'CHEVROLET' AS brandName
  UNION ALL
  SELECT 'CHRYSLER' AS brandName
  UNION ALL
  SELECT 'CITROEN' AS brandName
  UNION ALL
  SELECT 'CUPRA' AS brandName
  UNION ALL
  SELECT 'DACIA' AS brandName
  UNION ALL
  SELECT 'DAIHATSU' AS brandName
  UNION ALL
  SELECT 'DEEPAL' AS brandName
  UNION ALL
  SELECT 'DODGE' AS brandName
  UNION ALL
  SELECT 'DONGFENG' AS brandName
  UNION ALL
  SELECT 'DS' AS brandName
  UNION ALL
  SELECT 'FERRARI' AS brandName
  UNION ALL
  SELECT 'FIAT' AS brandName
  UNION ALL
  SELECT 'FORD' AS brandName
  UNION ALL
  SELECT 'FOTON' AS brandName
  UNION ALL
  SELECT 'GAC' AS brandName
  UNION ALL
  SELECT 'GEELY' AS brandName
  UNION ALL
  SELECT 'GENESIS' AS brandName
  UNION ALL
  SELECT 'HONDA' AS brandName
  UNION ALL
  SELECT 'HONGQI' AS brandName
  UNION ALL
  SELECT 'HYUNDAI' AS brandName
  UNION ALL
  SELECT 'IM' AS brandName
  UNION ALL
  SELECT 'INEOS' AS brandName
  UNION ALL
  SELECT 'INFINITI' AS brandName
  UNION ALL
  SELECT 'ISUZU' AS brandName
  UNION ALL
  SELECT 'JAC' AS brandName
  UNION ALL
  SELECT 'JAECOO' AS brandName
  UNION ALL
  SELECT 'JAGUAR' AS brandName
  UNION ALL
  SELECT 'JEEP' AS brandName
  UNION ALL
  SELECT 'KG MOBILITY' AS brandName
  UNION ALL
  SELECT 'KIA' AS brandName
  UNION ALL
  SELECT 'LAMBORGHINI' AS brandName
  UNION ALL
  SELECT 'LANCIA' AS brandName
  UNION ALL
  SELECT 'LAND ROVER' AS brandName
  UNION ALL
  SELECT 'LEAPMOTOR' AS brandName
  UNION ALL
  SELECT 'LEXUS' AS brandName
  UNION ALL
  SELECT 'LOTUS' AS brandName
  UNION ALL
  SELECT 'LYNK & CO' AS brandName
  UNION ALL
  SELECT 'MASERATI' AS brandName
  UNION ALL
  SELECT 'MAXUS' AS brandName
  UNION ALL
  SELECT 'MAZDA' AS brandName
  UNION ALL
  SELECT 'MERCEDES-BENZ' AS brandName
  UNION ALL
  SELECT 'MG' AS brandName
  UNION ALL
  SELECT 'MINI' AS brandName
  UNION ALL
  SELECT 'MITSUBISHI' AS brandName
  UNION ALL
  SELECT 'NIO' AS brandName
  UNION ALL
  SELECT 'NISSAN' AS brandName
  UNION ALL
  SELECT 'OMODA' AS brandName
  UNION ALL
  SELECT 'OPEL' AS brandName
  UNION ALL
  SELECT 'ORA' AS brandName
  UNION ALL
  SELECT 'PEUGEOT' AS brandName
  UNION ALL
  SELECT 'POLESTAR' AS brandName
  UNION ALL
  SELECT 'PORSCHE' AS brandName
  UNION ALL
  SELECT 'RENAULT' AS brandName
  UNION ALL
  SELECT 'ROLLS-ROYCE' AS brandName
  UNION ALL
  SELECT 'SEAT' AS brandName
  UNION ALL
  SELECT 'SERES' AS brandName
  UNION ALL
  SELECT 'SKODA' AS brandName
  UNION ALL
  SELECT 'SKYWELL' AS brandName
  UNION ALL
  SELECT 'SMART' AS brandName
  UNION ALL
  SELECT 'SSANGYONG' AS brandName
  UNION ALL
  SELECT 'SUBARU' AS brandName
  UNION ALL
  SELECT 'SUZUKI' AS brandName
  UNION ALL
  SELECT 'TESLA' AS brandName
  UNION ALL
  SELECT 'TOYOTA' AS brandName
  UNION ALL
  SELECT 'VOLKSWAGEN' AS brandName
  UNION ALL
  SELECT 'VOLVO' AS brandName
  UNION ALL
  SELECT 'VOYAH' AS brandName
  UNION ALL
  SELECT 'WEY' AS brandName
  UNION ALL
  SELECT 'XPENG' AS brandName
  UNION ALL
  SELECT 'ZEEKR' AS brandName
) b
WHERE NOT EXISTS (SELECT 1 FROM carbrands c WHERE c.brandName = b.brandName);

-- 3) Models (brand and type are looked up by name)
INSERT INTO carmodels (modelName, brandId, carTypeId)
SELECT s.modelName, b.brandId, t.carTypeId
FROM (
  -- AION (4)
  SELECT 'AION' AS brandName, 'Aion HT' AS modelName, 'SUV' AS carTypeName
  UNION ALL SELECT 'AION', 'Aion UT', 'Hatchback'
  UNION ALL SELECT 'AION', 'Aion V', 'SUV'
  UNION ALL SELECT 'AION', 'Aion Y', 'SUV'
  -- AIWAYS (2)
  UNION ALL SELECT 'AIWAYS', 'U5', 'SUV'
  UNION ALL SELECT 'AIWAYS', 'U6', 'SUV'
  -- ALFA ROMEO (10)
  UNION ALL SELECT 'ALFA ROMEO', '147', 'Hatchback'
  UNION ALL SELECT 'ALFA ROMEO', '156', 'Sedan'
  UNION ALL SELECT 'ALFA ROMEO', '159', 'Sedan'
  UNION ALL SELECT 'ALFA ROMEO', 'Giulia', 'Sedan'
  UNION ALL SELECT 'ALFA ROMEO', 'Giulietta', 'Hatchback'
  UNION ALL SELECT 'ALFA ROMEO', 'GT', 'Coupe'
  UNION ALL SELECT 'ALFA ROMEO', 'Junior', 'SUV'
  UNION ALL SELECT 'ALFA ROMEO', 'MiTo', 'Hatchback'
  UNION ALL SELECT 'ALFA ROMEO', 'Stelvio', 'SUV'
  UNION ALL SELECT 'ALFA ROMEO', 'Tonale', 'SUV'
  -- ASTON MARTIN (5)
  UNION ALL SELECT 'ASTON MARTIN', 'DB11', 'Coupe'
  UNION ALL SELECT 'ASTON MARTIN', 'DB12', 'Coupe'
  UNION ALL SELECT 'ASTON MARTIN', 'DBX', 'SUV'
  UNION ALL SELECT 'ASTON MARTIN', 'Rapide', 'Sedan'
  UNION ALL SELECT 'ASTON MARTIN', 'Vantage', 'Coupe'
  -- AUDI (19)
  UNION ALL SELECT 'AUDI', 'A1', 'Hatchback'
  UNION ALL SELECT 'AUDI', 'A3', 'Hatchback'
  UNION ALL SELECT 'AUDI', 'A4', 'Sedan'
  UNION ALL SELECT 'AUDI', 'A5', 'Hatchback'
  UNION ALL SELECT 'AUDI', 'A6', 'Sedan'
  UNION ALL SELECT 'AUDI', 'A7', 'Hatchback'
  UNION ALL SELECT 'AUDI', 'A8', 'Sedan'
  UNION ALL SELECT 'AUDI', 'e-tron', 'SUV'
  UNION ALL SELECT 'AUDI', 'Q2', 'SUV'
  UNION ALL SELECT 'AUDI', 'Q3', 'SUV'
  UNION ALL SELECT 'AUDI', 'Q4 e-tron', 'SUV'
  UNION ALL SELECT 'AUDI', 'Q5', 'SUV'
  UNION ALL SELECT 'AUDI', 'Q6 e-tron', 'SUV'
  UNION ALL SELECT 'AUDI', 'Q7', 'SUV'
  UNION ALL SELECT 'AUDI', 'Q8', 'SUV'
  UNION ALL SELECT 'AUDI', 'Q8 e-tron', 'SUV'
  UNION ALL SELECT 'AUDI', 'R8', 'Coupe'
  UNION ALL SELECT 'AUDI', 'RS Q3', 'SUV'
  UNION ALL SELECT 'AUDI', 'TT', 'Coupe'
  -- AVATR (1)
  UNION ALL SELECT 'AVATR', '11', 'SUV'
  -- BAIC (1)
  UNION ALL SELECT 'BAIC', 'EU5', 'Sedan'
  -- BENTLEY (3)
  UNION ALL SELECT 'BENTLEY', 'Bentayga', 'SUV'
  UNION ALL SELECT 'BENTLEY', 'Continental GT', 'Coupe'
  UNION ALL SELECT 'BENTLEY', 'Flying Spur', 'Sedan'
  -- BMW (24)
  UNION ALL SELECT 'BMW', '1 Series', 'Hatchback'
  UNION ALL SELECT 'BMW', '2 Series', 'Coupe'
  UNION ALL SELECT 'BMW', '3 Series', 'Sedan'
  UNION ALL SELECT 'BMW', '4 Series', 'Coupe'
  UNION ALL SELECT 'BMW', '5 Series', 'Sedan'
  UNION ALL SELECT 'BMW', '7 Series', 'Sedan'
  UNION ALL SELECT 'BMW', 'i3', 'Hatchback'
  UNION ALL SELECT 'BMW', 'i4', 'Sedan'
  UNION ALL SELECT 'BMW', 'i5', 'Sedan'
  UNION ALL SELECT 'BMW', 'i7', 'Sedan'
  UNION ALL SELECT 'BMW', 'i8', 'Coupe'
  UNION ALL SELECT 'BMW', 'iX', 'SUV'
  UNION ALL SELECT 'BMW', 'iX1', 'SUV'
  UNION ALL SELECT 'BMW', 'iX2', 'SUV'
  UNION ALL SELECT 'BMW', 'iX3', 'SUV'
  UNION ALL SELECT 'BMW', 'X1', 'SUV'
  UNION ALL SELECT 'BMW', 'X2', 'SUV'
  UNION ALL SELECT 'BMW', 'X3', 'SUV'
  UNION ALL SELECT 'BMW', 'X4', 'SUV'
  UNION ALL SELECT 'BMW', 'X5', 'SUV'
  UNION ALL SELECT 'BMW', 'X6', 'SUV'
  UNION ALL SELECT 'BMW', 'X7', 'SUV'
  UNION ALL SELECT 'BMW', 'XM', 'SUV'
  UNION ALL SELECT 'BMW', 'Z4', 'Convertible'
  -- BUICK (2)
  UNION ALL SELECT 'BUICK', 'LaCrosse', 'Sedan'
  UNION ALL SELECT 'BUICK', 'Lucerne', 'Sedan'
  -- BYD (11)
  UNION ALL SELECT 'BYD', 'Atto 2', 'SUV'
  UNION ALL SELECT 'BYD', 'Atto 3', 'SUV'
  UNION ALL SELECT 'BYD', 'Dolphin', 'Hatchback'
  UNION ALL SELECT 'BYD', 'Dolphin Surf', 'Hatchback'
  UNION ALL SELECT 'BYD', 'Han', 'Sedan'
  UNION ALL SELECT 'BYD', 'Seal', 'Sedan'
  UNION ALL SELECT 'BYD', 'Seal 5', 'Sedan'
  UNION ALL SELECT 'BYD', 'Seal U', 'SUV'
  UNION ALL SELECT 'BYD', 'Sealion 5', 'SUV'
  UNION ALL SELECT 'BYD', 'Sealion 7', 'SUV'
  UNION ALL SELECT 'BYD', 'Tang', 'SUV'
  -- CADILLAC (14)
  UNION ALL SELECT 'CADILLAC', 'ATS', 'Sedan'
  UNION ALL SELECT 'CADILLAC', 'CT5', 'Sedan'
  UNION ALL SELECT 'CADILLAC', 'CT6', 'Sedan'
  UNION ALL SELECT 'CADILLAC', 'CTS', 'Sedan'
  UNION ALL SELECT 'CADILLAC', 'Escalade', 'SUV'
  UNION ALL SELECT 'CADILLAC', 'Escalade IQ', 'SUV'
  UNION ALL SELECT 'CADILLAC', 'Lyriq', 'SUV'
  UNION ALL SELECT 'CADILLAC', 'Optiq', 'SUV'
  UNION ALL SELECT 'CADILLAC', 'SRX', 'SUV'
  UNION ALL SELECT 'CADILLAC', 'STS', 'Sedan'
  UNION ALL SELECT 'CADILLAC', 'Vistiq', 'SUV'
  UNION ALL SELECT 'CADILLAC', 'XT4', 'SUV'
  UNION ALL SELECT 'CADILLAC', 'XT5', 'SUV'
  UNION ALL SELECT 'CADILLAC', 'XT6', 'SUV'
  -- CHERY (7)
  UNION ALL SELECT 'CHERY', 'Arrizo 8', 'Sedan'
  UNION ALL SELECT 'CHERY', 'Lepas L8', 'SUV'
  UNION ALL SELECT 'CHERY', 'Tiggo 4', 'SUV'
  UNION ALL SELECT 'CHERY', 'Tiggo 4 Pro', 'SUV'
  UNION ALL SELECT 'CHERY', 'Tiggo 7 Pro', 'SUV'
  UNION ALL SELECT 'CHERY', 'Tiggo 8 Pro', 'SUV'
  UNION ALL SELECT 'CHERY', 'Tiggo 9', 'SUV'
  -- CHEVROLET (24)
  UNION ALL SELECT 'CHEVROLET', 'Alero', 'Sedan'
  UNION ALL SELECT 'CHEVROLET', 'Blazer', 'SUV'
  UNION ALL SELECT 'CHEVROLET', 'Bolt', 'Hatchback'
  UNION ALL SELECT 'CHEVROLET', 'Camaro', 'Coupe'
  UNION ALL SELECT 'CHEVROLET', 'Captiva', 'SUV'
  UNION ALL SELECT 'CHEVROLET', 'Cavalier', 'Sedan'
  UNION ALL SELECT 'CHEVROLET', 'Colorado', 'Pickup'
  UNION ALL SELECT 'CHEVROLET', 'Corvette', 'Coupe'
  UNION ALL SELECT 'CHEVROLET', 'Cruze', 'Sedan'
  UNION ALL SELECT 'CHEVROLET', 'Epica', 'Sedan'
  UNION ALL SELECT 'CHEVROLET', 'Equinox', 'SUV'
  UNION ALL SELECT 'CHEVROLET', 'Impala', 'Sedan'
  UNION ALL SELECT 'CHEVROLET', 'Malibu', 'Sedan'
  UNION ALL SELECT 'CHEVROLET', 'Optra', 'Sedan'
  UNION ALL SELECT 'CHEVROLET', 'Orlando', 'Minivan'
  UNION ALL SELECT 'CHEVROLET', 'Silverado', 'Pickup'
  UNION ALL SELECT 'CHEVROLET', 'Sonic', 'Hatchback'
  UNION ALL SELECT 'CHEVROLET', 'Spark', 'Hatchback'
  UNION ALL SELECT 'CHEVROLET', 'Suburban', 'SUV'
  UNION ALL SELECT 'CHEVROLET', 'Tahoe', 'SUV'
  UNION ALL SELECT 'CHEVROLET', 'Trailblazer', 'SUV'
  UNION ALL SELECT 'CHEVROLET', 'Traverse', 'SUV'
  UNION ALL SELECT 'CHEVROLET', 'Trax', 'SUV'
  UNION ALL SELECT 'CHEVROLET', 'Uplander', 'Minivan'
  -- CHRYSLER (7)
  UNION ALL SELECT 'CHRYSLER', '300C', 'Sedan'
  UNION ALL SELECT 'CHRYSLER', 'Grand Voyager', 'Minivan'
  UNION ALL SELECT 'CHRYSLER', 'Pacifica', 'Minivan'
  UNION ALL SELECT 'CHRYSLER', 'PT Cruiser', 'Hatchback'
  UNION ALL SELECT 'CHRYSLER', 'Sebring', 'Sedan'
  UNION ALL SELECT 'CHRYSLER', 'Town & Country', 'Minivan'
  UNION ALL SELECT 'CHRYSLER', 'Voyager', 'Minivan'
  -- CITROEN (16)
  UNION ALL SELECT 'CITROEN', 'Berlingo', 'Van'
  UNION ALL SELECT 'CITROEN', 'C-Elysee', 'Sedan'
  UNION ALL SELECT 'CITROEN', 'C1', 'Hatchback'
  UNION ALL SELECT 'CITROEN', 'C3', 'Hatchback'
  UNION ALL SELECT 'CITROEN', 'C3 Aircross', 'SUV'
  UNION ALL SELECT 'CITROEN', 'C3 Picasso', 'Minivan'
  UNION ALL SELECT 'CITROEN', 'C4', 'Hatchback'
  UNION ALL SELECT 'CITROEN', 'C4 Cactus', 'Hatchback'
  UNION ALL SELECT 'CITROEN', 'C4 Picasso', 'Minivan'
  UNION ALL SELECT 'CITROEN', 'C4 SpaceTourer', 'Minivan'
  UNION ALL SELECT 'CITROEN', 'C4 X', 'Sedan'
  UNION ALL SELECT 'CITROEN', 'C5', 'Sedan'
  UNION ALL SELECT 'CITROEN', 'C5 Aircross', 'SUV'
  UNION ALL SELECT 'CITROEN', 'Jumpy', 'Van'
  UNION ALL SELECT 'CITROEN', 'Nemo', 'Van'
  UNION ALL SELECT 'CITROEN', 'Xsara Picasso', 'Minivan'
  -- CUPRA (6)
  UNION ALL SELECT 'CUPRA', 'Ateca', 'SUV'
  UNION ALL SELECT 'CUPRA', 'Born', 'Hatchback'
  UNION ALL SELECT 'CUPRA', 'Formentor', 'SUV'
  UNION ALL SELECT 'CUPRA', 'Leon', 'Hatchback'
  UNION ALL SELECT 'CUPRA', 'Tavascan', 'SUV'
  UNION ALL SELECT 'CUPRA', 'Terramar', 'SUV'
  -- DACIA (9)
  UNION ALL SELECT 'DACIA', 'Bigster', 'SUV'
  UNION ALL SELECT 'DACIA', 'Dokker', 'Van'
  UNION ALL SELECT 'DACIA', 'Duster', 'SUV'
  UNION ALL SELECT 'DACIA', 'Jogger', 'Minivan'
  UNION ALL SELECT 'DACIA', 'Lodgy', 'Minivan'
  UNION ALL SELECT 'DACIA', 'Logan', 'Sedan'
  UNION ALL SELECT 'DACIA', 'Sandero', 'Hatchback'
  UNION ALL SELECT 'DACIA', 'Sandero Stepway', 'Hatchback'
  UNION ALL SELECT 'DACIA', 'Spring', 'SUV'
  -- DAIHATSU (5)
  UNION ALL SELECT 'DAIHATSU', 'Charade', 'Hatchback'
  UNION ALL SELECT 'DAIHATSU', 'Materia', 'Hatchback'
  UNION ALL SELECT 'DAIHATSU', 'Sirion', 'Hatchback'
  UNION ALL SELECT 'DAIHATSU', 'Terios', 'SUV'
  UNION ALL SELECT 'DAIHATSU', 'YRV', 'Hatchback'
  -- DEEPAL (2)
  UNION ALL SELECT 'DEEPAL', 'S05', 'SUV'
  UNION ALL SELECT 'DEEPAL', 'S07', 'SUV'
  -- DODGE (9)
  UNION ALL SELECT 'DODGE', 'Avenger', 'Sedan'
  UNION ALL SELECT 'DODGE', 'Caliber', 'Hatchback'
  UNION ALL SELECT 'DODGE', 'Challenger', 'Coupe'
  UNION ALL SELECT 'DODGE', 'Charger', 'Sedan'
  UNION ALL SELECT 'DODGE', 'Durango', 'SUV'
  UNION ALL SELECT 'DODGE', 'Grand Caravan', 'Minivan'
  UNION ALL SELECT 'DODGE', 'Journey', 'SUV'
  UNION ALL SELECT 'DODGE', 'Nitro', 'SUV'
  UNION ALL SELECT 'DODGE', 'RAM 1500', 'Pickup'
  -- DONGFENG (3)
  UNION ALL SELECT 'DONGFENG', 'Box', 'Hatchback'
  UNION ALL SELECT 'DONGFENG', 'M-Hero', 'SUV'
  UNION ALL SELECT 'DONGFENG', 'Mage', 'SUV'
  -- DS (5)
  UNION ALL SELECT 'DS', 'DS 3', 'Hatchback'
  UNION ALL SELECT 'DS', 'DS 3 Crossback', 'SUV'
  UNION ALL SELECT 'DS', 'DS 4', 'Hatchback'
  UNION ALL SELECT 'DS', 'DS 5', 'Hatchback'
  UNION ALL SELECT 'DS', 'DS 7', 'SUV'
  -- FERRARI (3)
  UNION ALL SELECT 'FERRARI', 'Portofino', 'Convertible'
  UNION ALL SELECT 'FERRARI', 'Purosangue', 'SUV'
  UNION ALL SELECT 'FERRARI', 'Roma', 'Coupe'
  -- FIAT (14)
  UNION ALL SELECT 'FIAT', '500', 'Hatchback'
  UNION ALL SELECT 'FIAT', '500L', 'Minivan'
  UNION ALL SELECT 'FIAT', '500X', 'SUV'
  UNION ALL SELECT 'FIAT', 'Bravo', 'Hatchback'
  UNION ALL SELECT 'FIAT', 'Doblo', 'Van'
  UNION ALL SELECT 'FIAT', 'Ducato', 'Van'
  UNION ALL SELECT 'FIAT', 'Fiorino', 'Van'
  UNION ALL SELECT 'FIAT', 'Fullback', 'Pickup'
  UNION ALL SELECT 'FIAT', 'Panda', 'Hatchback'
  UNION ALL SELECT 'FIAT', 'Punto', 'Hatchback'
  UNION ALL SELECT 'FIAT', 'Qubo', 'Van'
  UNION ALL SELECT 'FIAT', 'Scudo', 'Van'
  UNION ALL SELECT 'FIAT', 'Sedici', 'SUV'
  UNION ALL SELECT 'FIAT', 'Tipo', 'Sedan'
  -- FORD (21)
  UNION ALL SELECT 'FORD', 'Bronco', 'SUV'
  UNION ALL SELECT 'FORD', 'Bronco Sport', 'SUV'
  UNION ALL SELECT 'FORD', 'Edge', 'SUV'
  UNION ALL SELECT 'FORD', 'Expedition', 'SUV'
  UNION ALL SELECT 'FORD', 'Explorer', 'SUV'
  UNION ALL SELECT 'FORD', 'F-150', 'Pickup'
  UNION ALL SELECT 'FORD', 'Fiesta', 'Hatchback'
  UNION ALL SELECT 'FORD', 'Focus', 'Hatchback'
  UNION ALL SELECT 'FORD', 'Galaxy', 'Minivan'
  UNION ALL SELECT 'FORD', 'Kuga', 'SUV'
  UNION ALL SELECT 'FORD', 'Maverick', 'Pickup'
  UNION ALL SELECT 'FORD', 'Mondeo', 'Sedan'
  UNION ALL SELECT 'FORD', 'Mustang', 'Coupe'
  UNION ALL SELECT 'FORD', 'Mustang Mach-E', 'SUV'
  UNION ALL SELECT 'FORD', 'Puma', 'SUV'
  UNION ALL SELECT 'FORD', 'Ranger', 'Pickup'
  UNION ALL SELECT 'FORD', 'S-Max', 'Minivan'
  UNION ALL SELECT 'FORD', 'Tourneo Connect', 'Van'
  UNION ALL SELECT 'FORD', 'Tourneo Custom', 'Van'
  UNION ALL SELECT 'FORD', 'Transit', 'Van'
  UNION ALL SELECT 'FORD', 'Transit Custom', 'Van'
  -- FOTON (3)
  UNION ALL SELECT 'FOTON', 'e-Toano', 'Van'
  UNION ALL SELECT 'FOTON', 'e-View', 'Van'
  UNION ALL SELECT 'FOTON', 'Tunland', 'Pickup'
  -- GAC (1)
  UNION ALL SELECT 'GAC', 'GE3', 'SUV'
  -- GEELY (3)
  UNION ALL SELECT 'GEELY', 'EX5', 'SUV'
  UNION ALL SELECT 'GEELY', 'Geometry C', 'SUV'
  UNION ALL SELECT 'GEELY', 'Starray', 'SUV'
  -- GENESIS (6)
  UNION ALL SELECT 'GENESIS', 'G70', 'Sedan'
  UNION ALL SELECT 'GENESIS', 'G80', 'Sedan'
  UNION ALL SELECT 'GENESIS', 'G90', 'Sedan'
  UNION ALL SELECT 'GENESIS', 'GV60', 'SUV'
  UNION ALL SELECT 'GENESIS', 'GV70', 'SUV'
  UNION ALL SELECT 'GENESIS', 'GV80', 'SUV'
  -- HONDA (16)
  UNION ALL SELECT 'HONDA', 'Accord', 'Sedan'
  UNION ALL SELECT 'HONDA', 'City', 'Sedan'
  UNION ALL SELECT 'HONDA', 'Civic', 'Sedan'
  UNION ALL SELECT 'HONDA', 'CR-V', 'SUV'
  UNION ALL SELECT 'HONDA', 'CR-Z', 'Hatchback'
  UNION ALL SELECT 'HONDA', 'e:Ny1', 'SUV'
  UNION ALL SELECT 'HONDA', 'FR-V', 'Minivan'
  UNION ALL SELECT 'HONDA', 'HR-V', 'SUV'
  UNION ALL SELECT 'HONDA', 'Insight', 'Hatchback'
  UNION ALL SELECT 'HONDA', 'Jazz', 'Hatchback'
  UNION ALL SELECT 'HONDA', 'Legend', 'Sedan'
  UNION ALL SELECT 'HONDA', 'Odyssey', 'Minivan'
  UNION ALL SELECT 'HONDA', 'Pilot', 'SUV'
  UNION ALL SELECT 'HONDA', 'S2000', 'Convertible'
  UNION ALL SELECT 'HONDA', 'Stream', 'Minivan'
  UNION ALL SELECT 'HONDA', 'ZR-V', 'SUV'
  -- HONGQI (4)
  UNION ALL SELECT 'HONGQI', 'E-HS9', 'SUV'
  UNION ALL SELECT 'HONGQI', 'EH7', 'Sedan'
  UNION ALL SELECT 'HONGQI', 'EHS5', 'SUV'
  UNION ALL SELECT 'HONGQI', 'EHS7', 'SUV'
  -- HYUNDAI (29)
  UNION ALL SELECT 'HYUNDAI', 'Accent', 'Sedan'
  UNION ALL SELECT 'HYUNDAI', 'Atos', 'Hatchback'
  UNION ALL SELECT 'HYUNDAI', 'Bayon', 'SUV'
  UNION ALL SELECT 'HYUNDAI', 'Coupe', 'Coupe'
  UNION ALL SELECT 'HYUNDAI', 'Elantra', 'Sedan'
  UNION ALL SELECT 'HYUNDAI', 'Galloper', 'SUV'
  UNION ALL SELECT 'HYUNDAI', 'Getz', 'Hatchback'
  UNION ALL SELECT 'HYUNDAI', 'H1', 'Van'
  UNION ALL SELECT 'HYUNDAI', 'i10', 'Hatchback'
  UNION ALL SELECT 'HYUNDAI', 'i20', 'Hatchback'
  UNION ALL SELECT 'HYUNDAI', 'i25', 'Sedan'
  UNION ALL SELECT 'HYUNDAI', 'i30', 'Hatchback'
  UNION ALL SELECT 'HYUNDAI', 'i35', 'Sedan'
  UNION ALL SELECT 'HYUNDAI', 'i40', 'Sedan'
  UNION ALL SELECT 'HYUNDAI', 'Ioniq', 'Hatchback'
  UNION ALL SELECT 'HYUNDAI', 'Ioniq 5', 'SUV'
  UNION ALL SELECT 'HYUNDAI', 'Ioniq 6', 'Sedan'
  UNION ALL SELECT 'HYUNDAI', 'ix35', 'SUV'
  UNION ALL SELECT 'HYUNDAI', 'Kona', 'SUV'
  UNION ALL SELECT 'HYUNDAI', 'Matrix', 'Minivan'
  UNION ALL SELECT 'HYUNDAI', 'Palisade', 'SUV'
  UNION ALL SELECT 'HYUNDAI', 'Santa Fe', 'SUV'
  UNION ALL SELECT 'HYUNDAI', 'Sonata', 'Sedan'
  UNION ALL SELECT 'HYUNDAI', 'Staria', 'Minivan'
  UNION ALL SELECT 'HYUNDAI', 'Terracan', 'SUV'
  UNION ALL SELECT 'HYUNDAI', 'Trajet', 'Minivan'
  UNION ALL SELECT 'HYUNDAI', 'Tucson', 'SUV'
  UNION ALL SELECT 'HYUNDAI', 'Veloster', 'Hatchback'
  UNION ALL SELECT 'HYUNDAI', 'Venue', 'SUV'
  -- IM (2)
  UNION ALL SELECT 'IM', 'IM5', 'Sedan'
  UNION ALL SELECT 'IM', 'IM6', 'SUV'
  -- INEOS (1)
  UNION ALL SELECT 'INEOS', 'Grenadier', 'SUV'
  -- INFINITI (9)
  UNION ALL SELECT 'INFINITI', 'Q30', 'Hatchback'
  UNION ALL SELECT 'INFINITI', 'Q50', 'Sedan'
  UNION ALL SELECT 'INFINITI', 'Q60', 'Coupe'
  UNION ALL SELECT 'INFINITI', 'Q70', 'Sedan'
  UNION ALL SELECT 'INFINITI', 'QX30', 'SUV'
  UNION ALL SELECT 'INFINITI', 'QX50', 'SUV'
  UNION ALL SELECT 'INFINITI', 'QX55', 'SUV'
  UNION ALL SELECT 'INFINITI', 'QX60', 'SUV'
  UNION ALL SELECT 'INFINITI', 'QX70', 'SUV'
  -- ISUZU (3)
  UNION ALL SELECT 'ISUZU', 'D-Max', 'Pickup'
  UNION ALL SELECT 'ISUZU', 'Rodeo', 'SUV'
  UNION ALL SELECT 'ISUZU', 'Trooper', 'SUV'
  -- JAC (2)
  UNION ALL SELECT 'JAC', 'e-JS4', 'SUV'
  UNION ALL SELECT 'JAC', 'e-S2', 'SUV'
  -- JAECOO (3)
  UNION ALL SELECT 'JAECOO', 'Jaecoo 5', 'SUV'
  UNION ALL SELECT 'JAECOO', 'Jaecoo 7', 'SUV'
  UNION ALL SELECT 'JAECOO', 'Jaecoo 8', 'SUV'
  -- JAGUAR (10)
  UNION ALL SELECT 'JAGUAR', 'E-Pace', 'SUV'
  UNION ALL SELECT 'JAGUAR', 'F-Pace', 'SUV'
  UNION ALL SELECT 'JAGUAR', 'F-Type', 'Coupe'
  UNION ALL SELECT 'JAGUAR', 'I-Pace', 'SUV'
  UNION ALL SELECT 'JAGUAR', 'S-Type', 'Sedan'
  UNION ALL SELECT 'JAGUAR', 'X-Type', 'Sedan'
  UNION ALL SELECT 'JAGUAR', 'XE', 'Sedan'
  UNION ALL SELECT 'JAGUAR', 'XF', 'Sedan'
  UNION ALL SELECT 'JAGUAR', 'XJ', 'Sedan'
  UNION ALL SELECT 'JAGUAR', 'XK', 'Coupe'
  -- JEEP (11)
  UNION ALL SELECT 'JEEP', 'Avenger', 'SUV'
  UNION ALL SELECT 'JEEP', 'Cherokee', 'SUV'
  UNION ALL SELECT 'JEEP', 'Commander', 'SUV'
  UNION ALL SELECT 'JEEP', 'Compass', 'SUV'
  UNION ALL SELECT 'JEEP', 'Gladiator', 'Pickup'
  UNION ALL SELECT 'JEEP', 'Grand Cherokee', 'SUV'
  UNION ALL SELECT 'JEEP', 'Grand Wagoneer', 'SUV'
  UNION ALL SELECT 'JEEP', 'Patriot', 'SUV'
  UNION ALL SELECT 'JEEP', 'Renegade', 'SUV'
  UNION ALL SELECT 'JEEP', 'Wagoneer', 'SUV'
  UNION ALL SELECT 'JEEP', 'Wrangler', 'SUV'
  -- KG MOBILITY (4)
  UNION ALL SELECT 'KG MOBILITY', 'Musso', 'Pickup'
  UNION ALL SELECT 'KG MOBILITY', 'Rexton', 'SUV'
  UNION ALL SELECT 'KG MOBILITY', 'Tivoli', 'SUV'
  UNION ALL SELECT 'KG MOBILITY', 'Torres', 'SUV'
  -- KIA (22)
  UNION ALL SELECT 'KIA', 'Carens', 'Minivan'
  UNION ALL SELECT 'KIA', 'Carnival', 'Minivan'
  UNION ALL SELECT 'KIA', 'Ceed', 'Hatchback'
  UNION ALL SELECT 'KIA', 'Cerato', 'Sedan'
  UNION ALL SELECT 'KIA', 'EV3', 'SUV'
  UNION ALL SELECT 'KIA', 'EV5', 'SUV'
  UNION ALL SELECT 'KIA', 'EV6', 'SUV'
  UNION ALL SELECT 'KIA', 'EV9', 'SUV'
  UNION ALL SELECT 'KIA', 'Forte', 'Sedan'
  UNION ALL SELECT 'KIA', 'K5', 'Sedan'
  UNION ALL SELECT 'KIA', 'Magentis', 'Sedan'
  UNION ALL SELECT 'KIA', 'Niro', 'SUV'
  UNION ALL SELECT 'KIA', 'Optima', 'Sedan'
  UNION ALL SELECT 'KIA', 'Picanto', 'Hatchback'
  UNION ALL SELECT 'KIA', 'Rio', 'Hatchback'
  UNION ALL SELECT 'KIA', 'Seltos', 'SUV'
  UNION ALL SELECT 'KIA', 'Sorento', 'SUV'
  UNION ALL SELECT 'KIA', 'Soul', 'Hatchback'
  UNION ALL SELECT 'KIA', 'Sportage', 'SUV'
  UNION ALL SELECT 'KIA', 'Stinger', 'Hatchback'
  UNION ALL SELECT 'KIA', 'Stonic', 'SUV'
  UNION ALL SELECT 'KIA', 'XCeed', 'Hatchback'
  -- LAMBORGHINI (3)
  UNION ALL SELECT 'LAMBORGHINI', 'Huracan', 'Coupe'
  UNION ALL SELECT 'LAMBORGHINI', 'Revuelto', 'Coupe'
  UNION ALL SELECT 'LAMBORGHINI', 'Urus', 'SUV'
  -- LANCIA (1)
  UNION ALL SELECT 'LANCIA', 'Delta', 'Hatchback'
  -- LAND ROVER (8)
  UNION ALL SELECT 'LAND ROVER', 'Defender', 'SUV'
  UNION ALL SELECT 'LAND ROVER', 'Discovery', 'SUV'
  UNION ALL SELECT 'LAND ROVER', 'Discovery Sport', 'SUV'
  UNION ALL SELECT 'LAND ROVER', 'Freelander', 'SUV'
  UNION ALL SELECT 'LAND ROVER', 'Range Rover', 'SUV'
  UNION ALL SELECT 'LAND ROVER', 'Range Rover Evoque', 'SUV'
  UNION ALL SELECT 'LAND ROVER', 'Range Rover Sport', 'SUV'
  UNION ALL SELECT 'LAND ROVER', 'Range Rover Velar', 'SUV'
  -- LEAPMOTOR (4)
  UNION ALL SELECT 'LEAPMOTOR', 'B05', 'Hatchback'
  UNION ALL SELECT 'LEAPMOTOR', 'B10', 'SUV'
  UNION ALL SELECT 'LEAPMOTOR', 'C10', 'SUV'
  UNION ALL SELECT 'LEAPMOTOR', 'T03', 'Hatchback'
  -- LEXUS (16)
  UNION ALL SELECT 'LEXUS', 'CT', 'Hatchback'
  UNION ALL SELECT 'LEXUS', 'ES', 'Sedan'
  UNION ALL SELECT 'LEXUS', 'GS', 'Sedan'
  UNION ALL SELECT 'LEXUS', 'GX', 'SUV'
  UNION ALL SELECT 'LEXUS', 'IS', 'Sedan'
  UNION ALL SELECT 'LEXUS', 'LBX', 'SUV'
  UNION ALL SELECT 'LEXUS', 'LC', 'Coupe'
  UNION ALL SELECT 'LEXUS', 'LM', 'Minivan'
  UNION ALL SELECT 'LEXUS', 'LS', 'Sedan'
  UNION ALL SELECT 'LEXUS', 'LX', 'SUV'
  UNION ALL SELECT 'LEXUS', 'NX', 'SUV'
  UNION ALL SELECT 'LEXUS', 'RC', 'Coupe'
  UNION ALL SELECT 'LEXUS', 'RX', 'SUV'
  UNION ALL SELECT 'LEXUS', 'RZ', 'SUV'
  UNION ALL SELECT 'LEXUS', 'TX', 'SUV'
  UNION ALL SELECT 'LEXUS', 'UX', 'SUV'
  -- LOTUS (1)
  UNION ALL SELECT 'LOTUS', 'Emira', 'Coupe'
  -- LYNK & CO (3)
  UNION ALL SELECT 'LYNK & CO', '01', 'SUV'
  UNION ALL SELECT 'LYNK & CO', '02', 'SUV'
  UNION ALL SELECT 'LYNK & CO', '08', 'SUV'
  -- MASERATI (6)
  UNION ALL SELECT 'MASERATI', 'Ghibli', 'Sedan'
  UNION ALL SELECT 'MASERATI', 'GranTurismo', 'Coupe'
  UNION ALL SELECT 'MASERATI', 'Grecale', 'SUV'
  UNION ALL SELECT 'MASERATI', 'Levante', 'SUV'
  UNION ALL SELECT 'MASERATI', 'MC20', 'Coupe'
  UNION ALL SELECT 'MASERATI', 'Quattroporte', 'Sedan'
  -- MAXUS (10)
  UNION ALL SELECT 'MAXUS', 'eDeliver 3', 'Van'
  UNION ALL SELECT 'MAXUS', 'eDeliver 5', 'Van'
  UNION ALL SELECT 'MAXUS', 'eDeliver 7', 'Van'
  UNION ALL SELECT 'MAXUS', 'eDeliver 9', 'Van'
  UNION ALL SELECT 'MAXUS', 'eTerron 9', 'Pickup'
  UNION ALL SELECT 'MAXUS', 'Euniq 5', 'Minivan'
  UNION ALL SELECT 'MAXUS', 'Euniq 6', 'Minivan'
  UNION ALL SELECT 'MAXUS', 'Mifa 7', 'Minivan'
  UNION ALL SELECT 'MAXUS', 'Mifa 9', 'Minivan'
  UNION ALL SELECT 'MAXUS', 'V80', 'Van'
  -- MAZDA (18)
  UNION ALL SELECT 'MAZDA', 'BT-50', 'Pickup'
  UNION ALL SELECT 'MAZDA', 'CX-3', 'SUV'
  UNION ALL SELECT 'MAZDA', 'CX-30', 'SUV'
  UNION ALL SELECT 'MAZDA', 'CX-5', 'SUV'
  UNION ALL SELECT 'MAZDA', 'CX-60', 'SUV'
  UNION ALL SELECT 'MAZDA', 'CX-9', 'SUV'
  UNION ALL SELECT 'MAZDA', 'CX-90', 'SUV'
  UNION ALL SELECT 'MAZDA', 'Demio', 'Hatchback'
  UNION ALL SELECT 'MAZDA', 'Mazda 2', 'Hatchback'
  UNION ALL SELECT 'MAZDA', 'Mazda 3', 'Sedan'
  UNION ALL SELECT 'MAZDA', 'Mazda 323', 'Sedan'
  UNION ALL SELECT 'MAZDA', 'Mazda 5', 'Minivan'
  UNION ALL SELECT 'MAZDA', 'Mazda 6', 'Sedan'
  UNION ALL SELECT 'MAZDA', 'Mazda 626', 'Sedan'
  UNION ALL SELECT 'MAZDA', 'MPV', 'Minivan'
  UNION ALL SELECT 'MAZDA', 'MX-30', 'SUV'
  UNION ALL SELECT 'MAZDA', 'MX-5', 'Convertible'
  UNION ALL SELECT 'MAZDA', 'Premacy', 'Minivan'
  -- MERCEDES-BENZ (28)
  UNION ALL SELECT 'MERCEDES-BENZ', 'A-Class', 'Hatchback'
  UNION ALL SELECT 'MERCEDES-BENZ', 'B-Class', 'Hatchback'
  UNION ALL SELECT 'MERCEDES-BENZ', 'C-Class', 'Sedan'
  UNION ALL SELECT 'MERCEDES-BENZ', 'Citan', 'Van'
  UNION ALL SELECT 'MERCEDES-BENZ', 'CLA', 'Sedan'
  UNION ALL SELECT 'MERCEDES-BENZ', 'CLK', 'Coupe'
  UNION ALL SELECT 'MERCEDES-BENZ', 'CLS', 'Coupe'
  UNION ALL SELECT 'MERCEDES-BENZ', 'E-Class', 'Sedan'
  UNION ALL SELECT 'MERCEDES-BENZ', 'EQA', 'SUV'
  UNION ALL SELECT 'MERCEDES-BENZ', 'EQB', 'SUV'
  UNION ALL SELECT 'MERCEDES-BENZ', 'EQC', 'SUV'
  UNION ALL SELECT 'MERCEDES-BENZ', 'G-Class', 'SUV'
  UNION ALL SELECT 'MERCEDES-BENZ', 'GL', 'SUV'
  UNION ALL SELECT 'MERCEDES-BENZ', 'GLA', 'SUV'
  UNION ALL SELECT 'MERCEDES-BENZ', 'GLB', 'SUV'
  UNION ALL SELECT 'MERCEDES-BENZ', 'GLC', 'SUV'
  UNION ALL SELECT 'MERCEDES-BENZ', 'GLE', 'SUV'
  UNION ALL SELECT 'MERCEDES-BENZ', 'GLK', 'SUV'
  UNION ALL SELECT 'MERCEDES-BENZ', 'GLS', 'SUV'
  UNION ALL SELECT 'MERCEDES-BENZ', 'Maybach', 'Sedan'
  UNION ALL SELECT 'MERCEDES-BENZ', 'ML', 'SUV'
  UNION ALL SELECT 'MERCEDES-BENZ', 'S-Class', 'Sedan'
  UNION ALL SELECT 'MERCEDES-BENZ', 'SL', 'Convertible'
  UNION ALL SELECT 'MERCEDES-BENZ', 'SLC', 'Convertible'
  UNION ALL SELECT 'MERCEDES-BENZ', 'SLK', 'Convertible'
  UNION ALL SELECT 'MERCEDES-BENZ', 'Sprinter', 'Van'
  UNION ALL SELECT 'MERCEDES-BENZ', 'V-Class', 'Minivan'
  UNION ALL SELECT 'MERCEDES-BENZ', 'Vito', 'Van'
  -- MG (12)
  UNION ALL SELECT 'MG', 'Cyberster', 'Convertible'
  UNION ALL SELECT 'MG', 'eHS', 'SUV'
  UNION ALL SELECT 'MG', 'HS', 'SUV'
  UNION ALL SELECT 'MG', 'Marvel R', 'SUV'
  UNION ALL SELECT 'MG', 'MG 550', 'Sedan'
  UNION ALL SELECT 'MG', 'MG3', 'Hatchback'
  UNION ALL SELECT 'MG', 'MG4', 'Hatchback'
  UNION ALL SELECT 'MG', 'MG5', 'Wagon'
  UNION ALL SELECT 'MG', 'S5', 'SUV'
  UNION ALL SELECT 'MG', 'S6', 'SUV'
  UNION ALL SELECT 'MG', 'S9', 'SUV'
  UNION ALL SELECT 'MG', 'ZS', 'SUV'
  -- MINI (3)
  UNION ALL SELECT 'MINI', 'Clubman', 'Wagon'
  UNION ALL SELECT 'MINI', 'Cooper', 'Hatchback'
  UNION ALL SELECT 'MINI', 'Countryman', 'SUV'
  -- MITSUBISHI (14)
  UNION ALL SELECT 'MITSUBISHI', 'ASX', 'SUV'
  UNION ALL SELECT 'MITSUBISHI', 'Attrage', 'Sedan'
  UNION ALL SELECT 'MITSUBISHI', 'Carisma', 'Sedan'
  UNION ALL SELECT 'MITSUBISHI', 'Colt', 'Hatchback'
  UNION ALL SELECT 'MITSUBISHI', 'Eclipse Cross', 'SUV'
  UNION ALL SELECT 'MITSUBISHI', 'Galant', 'Sedan'
  UNION ALL SELECT 'MITSUBISHI', 'Grandis', 'Minivan'
  UNION ALL SELECT 'MITSUBISHI', 'L200', 'Pickup'
  UNION ALL SELECT 'MITSUBISHI', 'Lancer', 'Sedan'
  UNION ALL SELECT 'MITSUBISHI', 'Montero', 'SUV'
  UNION ALL SELECT 'MITSUBISHI', 'Outlander', 'SUV'
  UNION ALL SELECT 'MITSUBISHI', 'Pajero', 'SUV'
  UNION ALL SELECT 'MITSUBISHI', 'Space Star', 'Hatchback'
  UNION ALL SELECT 'MITSUBISHI', 'Space Wagon', 'Minivan'
  -- NIO (6)
  UNION ALL SELECT 'NIO', 'EL6', 'SUV'
  UNION ALL SELECT 'NIO', 'EL7', 'SUV'
  UNION ALL SELECT 'NIO', 'EL8', 'SUV'
  UNION ALL SELECT 'NIO', 'ES8', 'SUV'
  UNION ALL SELECT 'NIO', 'ET5', 'Sedan'
  UNION ALL SELECT 'NIO', 'ET7', 'Sedan'
  -- NISSAN (22)
  UNION ALL SELECT 'NISSAN', '370Z', 'Coupe'
  UNION ALL SELECT 'NISSAN', 'Almera', 'Sedan'
  UNION ALL SELECT 'NISSAN', 'Altima', 'Sedan'
  UNION ALL SELECT 'NISSAN', 'Armada', 'SUV'
  UNION ALL SELECT 'NISSAN', 'GT-R', 'Coupe'
  UNION ALL SELECT 'NISSAN', 'Juke', 'SUV'
  UNION ALL SELECT 'NISSAN', 'Leaf', 'Hatchback'
  UNION ALL SELECT 'NISSAN', 'Maxima', 'Sedan'
  UNION ALL SELECT 'NISSAN', 'Micra', 'Hatchback'
  UNION ALL SELECT 'NISSAN', 'Murano', 'SUV'
  UNION ALL SELECT 'NISSAN', 'Navara', 'Pickup'
  UNION ALL SELECT 'NISSAN', 'Note', 'Hatchback'
  UNION ALL SELECT 'NISSAN', 'NV200', 'Van'
  UNION ALL SELECT 'NISSAN', 'Pathfinder', 'SUV'
  UNION ALL SELECT 'NISSAN', 'Patrol', 'SUV'
  UNION ALL SELECT 'NISSAN', 'Primera', 'Sedan'
  UNION ALL SELECT 'NISSAN', 'Qashqai', 'SUV'
  UNION ALL SELECT 'NISSAN', 'Sentra', 'Sedan'
  UNION ALL SELECT 'NISSAN', 'Terrano', 'SUV'
  UNION ALL SELECT 'NISSAN', 'Tiida', 'Sedan'
  UNION ALL SELECT 'NISSAN', 'X-Trail', 'SUV'
  UNION ALL SELECT 'NISSAN', 'Z', 'Coupe'
  -- OMODA (3)
  UNION ALL SELECT 'OMODA', 'Omoda 4', 'SUV'
  UNION ALL SELECT 'OMODA', 'Omoda 7', 'SUV'
  UNION ALL SELECT 'OMODA', 'Omoda 9', 'SUV'
  -- OPEL (13)
  UNION ALL SELECT 'OPEL', 'Adam', 'Hatchback'
  UNION ALL SELECT 'OPEL', 'Astra', 'Hatchback'
  UNION ALL SELECT 'OPEL', 'Combo', 'Van'
  UNION ALL SELECT 'OPEL', 'Corsa', 'Hatchback'
  UNION ALL SELECT 'OPEL', 'Crossland', 'SUV'
  UNION ALL SELECT 'OPEL', 'Frontera', 'SUV'
  UNION ALL SELECT 'OPEL', 'Grandland', 'SUV'
  UNION ALL SELECT 'OPEL', 'Insignia', 'Hatchback'
  UNION ALL SELECT 'OPEL', 'Meriva', 'Minivan'
  UNION ALL SELECT 'OPEL', 'Mokka', 'SUV'
  UNION ALL SELECT 'OPEL', 'Vectra', 'Sedan'
  UNION ALL SELECT 'OPEL', 'Vivaro', 'Van'
  UNION ALL SELECT 'OPEL', 'Zafira', 'Minivan'
  -- ORA (2)
  UNION ALL SELECT 'ORA', 'Funky Cat', 'Hatchback'
  UNION ALL SELECT 'ORA', 'Ora 07', 'Sedan'
  -- PEUGEOT (22)
  UNION ALL SELECT 'PEUGEOT', '107', 'Hatchback'
  UNION ALL SELECT 'PEUGEOT', '108', 'Hatchback'
  UNION ALL SELECT 'PEUGEOT', '2008', 'SUV'
  UNION ALL SELECT 'PEUGEOT', '206', 'Hatchback'
  UNION ALL SELECT 'PEUGEOT', '207', 'Hatchback'
  UNION ALL SELECT 'PEUGEOT', '208', 'Hatchback'
  UNION ALL SELECT 'PEUGEOT', '3008', 'SUV'
  UNION ALL SELECT 'PEUGEOT', '301', 'Sedan'
  UNION ALL SELECT 'PEUGEOT', '306', 'Hatchback'
  UNION ALL SELECT 'PEUGEOT', '307', 'Hatchback'
  UNION ALL SELECT 'PEUGEOT', '308', 'Hatchback'
  UNION ALL SELECT 'PEUGEOT', '406', 'Sedan'
  UNION ALL SELECT 'PEUGEOT', '407', 'Sedan'
  UNION ALL SELECT 'PEUGEOT', '408', 'Hatchback'
  UNION ALL SELECT 'PEUGEOT', '5008', 'Minivan'
  UNION ALL SELECT 'PEUGEOT', '508', 'Sedan'
  UNION ALL SELECT 'PEUGEOT', 'Boxer', 'Van'
  UNION ALL SELECT 'PEUGEOT', 'Expert', 'Van'
  UNION ALL SELECT 'PEUGEOT', 'Partner', 'Van'
  UNION ALL SELECT 'PEUGEOT', 'RCZ', 'Coupe'
  UNION ALL SELECT 'PEUGEOT', 'Rifter', 'Van'
  UNION ALL SELECT 'PEUGEOT', 'Traveller', 'Van'
  -- POLESTAR (1)
  UNION ALL SELECT 'POLESTAR', 'Polestar 2', 'Hatchback'
  -- PORSCHE (7)
  UNION ALL SELECT 'PORSCHE', '718 Boxster', 'Convertible'
  UNION ALL SELECT 'PORSCHE', '718 Cayman', 'Coupe'
  UNION ALL SELECT 'PORSCHE', '911', 'Coupe'
  UNION ALL SELECT 'PORSCHE', 'Cayenne', 'SUV'
  UNION ALL SELECT 'PORSCHE', 'Macan', 'SUV'
  UNION ALL SELECT 'PORSCHE', 'Panamera', 'Sedan'
  UNION ALL SELECT 'PORSCHE', 'Taycan', 'Sedan'
  -- RENAULT (19)
  UNION ALL SELECT 'RENAULT', 'Arkana', 'SUV'
  UNION ALL SELECT 'RENAULT', 'Austral', 'SUV'
  UNION ALL SELECT 'RENAULT', 'Captur', 'SUV'
  UNION ALL SELECT 'RENAULT', 'Clio', 'Hatchback'
  UNION ALL SELECT 'RENAULT', 'Fluence', 'Sedan'
  UNION ALL SELECT 'RENAULT', 'Kadjar', 'SUV'
  UNION ALL SELECT 'RENAULT', 'Kangoo', 'Van'
  UNION ALL SELECT 'RENAULT', 'Koleos', 'SUV'
  UNION ALL SELECT 'RENAULT', 'Latitude', 'Sedan'
  UNION ALL SELECT 'RENAULT', 'Master', 'Van'
  UNION ALL SELECT 'RENAULT', 'Megane', 'Sedan'
  UNION ALL SELECT 'RENAULT', 'Renault 5', 'Hatchback'
  UNION ALL SELECT 'RENAULT', 'Scenic', 'Minivan'
  UNION ALL SELECT 'RENAULT', 'Symbioz', 'SUV'
  UNION ALL SELECT 'RENAULT', 'Symbol', 'Sedan'
  UNION ALL SELECT 'RENAULT', 'Thalia', 'Sedan'
  UNION ALL SELECT 'RENAULT', 'Trafic', 'Van'
  UNION ALL SELECT 'RENAULT', 'Twingo', 'Hatchback'
  UNION ALL SELECT 'RENAULT', 'Zoe', 'Hatchback'
  -- ROLLS-ROYCE (4)
  UNION ALL SELECT 'ROLLS-ROYCE', 'Cullinan', 'SUV'
  UNION ALL SELECT 'ROLLS-ROYCE', 'Ghost', 'Sedan'
  UNION ALL SELECT 'ROLLS-ROYCE', 'Phantom', 'Sedan'
  UNION ALL SELECT 'ROLLS-ROYCE', 'Spectre', 'Coupe'
  -- SEAT (9)
  UNION ALL SELECT 'SEAT', 'Alhambra', 'Minivan'
  UNION ALL SELECT 'SEAT', 'Altea', 'Minivan'
  UNION ALL SELECT 'SEAT', 'Arona', 'SUV'
  UNION ALL SELECT 'SEAT', 'Ateca', 'SUV'
  UNION ALL SELECT 'SEAT', 'Cordoba', 'Sedan'
  UNION ALL SELECT 'SEAT', 'Ibiza', 'Hatchback'
  UNION ALL SELECT 'SEAT', 'Leon', 'Hatchback'
  UNION ALL SELECT 'SEAT', 'Mii', 'Hatchback'
  UNION ALL SELECT 'SEAT', 'Tarraco', 'SUV'
  -- SERES (3)
  UNION ALL SELECT 'SERES', 'Seres 3', 'SUV'
  UNION ALL SELECT 'SERES', 'Seres 5', 'SUV'
  UNION ALL SELECT 'SERES', 'Seres M5', 'SUV'
  -- SKODA (12)
  UNION ALL SELECT 'SKODA', 'Citigo', 'Hatchback'
  UNION ALL SELECT 'SKODA', 'Elroq', 'SUV'
  UNION ALL SELECT 'SKODA', 'Enyaq', 'SUV'
  UNION ALL SELECT 'SKODA', 'Fabia', 'Hatchback'
  UNION ALL SELECT 'SKODA', 'Kamiq', 'SUV'
  UNION ALL SELECT 'SKODA', 'Karoq', 'SUV'
  UNION ALL SELECT 'SKODA', 'Kodiaq', 'SUV'
  UNION ALL SELECT 'SKODA', 'Octavia', 'Sedan'
  UNION ALL SELECT 'SKODA', 'Rapid', 'Sedan'
  UNION ALL SELECT 'SKODA', 'Scala', 'Hatchback'
  UNION ALL SELECT 'SKODA', 'Superb', 'Sedan'
  UNION ALL SELECT 'SKODA', 'Yeti', 'SUV'
  -- SKYWELL (1)
  UNION ALL SELECT 'SKYWELL', 'ET5', 'SUV'
  -- SMART (5)
  UNION ALL SELECT 'SMART', '#1', 'SUV'
  UNION ALL SELECT 'SMART', '#3', 'SUV'
  UNION ALL SELECT 'SMART', '#5', 'SUV'
  UNION ALL SELECT 'SMART', 'Forfour', 'Hatchback'
  UNION ALL SELECT 'SMART', 'Fortwo', 'Coupe'
  -- SSANGYONG (6)
  UNION ALL SELECT 'SSANGYONG', 'Korando', 'SUV'
  UNION ALL SELECT 'SSANGYONG', 'Kyron', 'SUV'
  UNION ALL SELECT 'SSANGYONG', 'Musso', 'Pickup'
  UNION ALL SELECT 'SSANGYONG', 'Rexton', 'SUV'
  UNION ALL SELECT 'SSANGYONG', 'Rodius', 'Minivan'
  UNION ALL SELECT 'SSANGYONG', 'Tivoli', 'SUV'
  -- SUBARU (10)
  UNION ALL SELECT 'SUBARU', 'BRZ', 'Coupe'
  UNION ALL SELECT 'SUBARU', 'Crosstrek', 'SUV'
  UNION ALL SELECT 'SUBARU', 'Forester', 'SUV'
  UNION ALL SELECT 'SUBARU', 'Impreza', 'Sedan'
  UNION ALL SELECT 'SUBARU', 'Levorg', 'Wagon'
  UNION ALL SELECT 'SUBARU', 'Outback', 'SUV'
  UNION ALL SELECT 'SUBARU', 'Solterra', 'SUV'
  UNION ALL SELECT 'SUBARU', 'Tribeca', 'SUV'
  UNION ALL SELECT 'SUBARU', 'WRX', 'Sedan'
  UNION ALL SELECT 'SUBARU', 'XV', 'SUV'
  -- SUZUKI (12)
  UNION ALL SELECT 'SUZUKI', 'Alto', 'Hatchback'
  UNION ALL SELECT 'SUZUKI', 'Baleno', 'Hatchback'
  UNION ALL SELECT 'SUZUKI', 'Celerio', 'Hatchback'
  UNION ALL SELECT 'SUZUKI', 'e Vitara', 'SUV'
  UNION ALL SELECT 'SUZUKI', 'Grand Vitara', 'SUV'
  UNION ALL SELECT 'SUZUKI', 'Ignis', 'Hatchback'
  UNION ALL SELECT 'SUZUKI', 'Jimny', 'SUV'
  UNION ALL SELECT 'SUZUKI', 'S-Cross', 'SUV'
  UNION ALL SELECT 'SUZUKI', 'Splash', 'Hatchback'
  UNION ALL SELECT 'SUZUKI', 'Swace', 'Wagon'
  UNION ALL SELECT 'SUZUKI', 'Swift', 'Hatchback'
  UNION ALL SELECT 'SUZUKI', 'Vitara', 'SUV'
  -- TESLA (4)
  UNION ALL SELECT 'TESLA', 'Model 3', 'Sedan'
  UNION ALL SELECT 'TESLA', 'Model S', 'Sedan'
  UNION ALL SELECT 'TESLA', 'Model X', 'SUV'
  UNION ALL SELECT 'TESLA', 'Model Y', 'SUV'
  -- TOYOTA (28)
  UNION ALL SELECT 'TOYOTA', '4Runner', 'SUV'
  UNION ALL SELECT 'TOYOTA', 'Auris', 'Hatchback'
  UNION ALL SELECT 'TOYOTA', 'Avensis', 'Sedan'
  UNION ALL SELECT 'TOYOTA', 'Aygo', 'Hatchback'
  UNION ALL SELECT 'TOYOTA', 'Aygo X', 'SUV'
  UNION ALL SELECT 'TOYOTA', 'bZ4X', 'SUV'
  UNION ALL SELECT 'TOYOTA', 'C-HR', 'SUV'
  UNION ALL SELECT 'TOYOTA', 'Camry', 'Sedan'
  UNION ALL SELECT 'TOYOTA', 'Corolla', 'Sedan'
  UNION ALL SELECT 'TOYOTA', 'Corolla Cross', 'SUV'
  UNION ALL SELECT 'TOYOTA', 'GR86', 'Coupe'
  UNION ALL SELECT 'TOYOTA', 'Hiace', 'Van'
  UNION ALL SELECT 'TOYOTA', 'Highlander', 'SUV'
  UNION ALL SELECT 'TOYOTA', 'Hilux', 'Pickup'
  UNION ALL SELECT 'TOYOTA', 'Land Cruiser', 'SUV'
  UNION ALL SELECT 'TOYOTA', 'Land Cruiser Prado', 'SUV'
  UNION ALL SELECT 'TOYOTA', 'Prius', 'Hatchback'
  UNION ALL SELECT 'TOYOTA', 'Prius Plus', 'Minivan'
  UNION ALL SELECT 'TOYOTA', 'Proace', 'Van'
  UNION ALL SELECT 'TOYOTA', 'RAV4', 'SUV'
  UNION ALL SELECT 'TOYOTA', 'Sequoia', 'SUV'
  UNION ALL SELECT 'TOYOTA', 'Sienna', 'Minivan'
  UNION ALL SELECT 'TOYOTA', 'Supra', 'Coupe'
  UNION ALL SELECT 'TOYOTA', 'Tundra', 'Pickup'
  UNION ALL SELECT 'TOYOTA', 'Verso', 'Minivan'
  UNION ALL SELECT 'TOYOTA', 'Yaris', 'Hatchback'
  UNION ALL SELECT 'TOYOTA', 'Yaris Cross', 'SUV'
  UNION ALL SELECT 'TOYOTA', 'Yaris Verso', 'Minivan'
  -- VOLKSWAGEN (30)
  UNION ALL SELECT 'VOLKSWAGEN', 'Amarok', 'Pickup'
  UNION ALL SELECT 'VOLKSWAGEN', 'Arteon', 'Hatchback'
  UNION ALL SELECT 'VOLKSWAGEN', 'Atlas', 'SUV'
  UNION ALL SELECT 'VOLKSWAGEN', 'Beetle', 'Hatchback'
  UNION ALL SELECT 'VOLKSWAGEN', 'Bora', 'Sedan'
  UNION ALL SELECT 'VOLKSWAGEN', 'Caddy', 'Van'
  UNION ALL SELECT 'VOLKSWAGEN', 'Caravelle', 'Van'
  UNION ALL SELECT 'VOLKSWAGEN', 'CC', 'Sedan'
  UNION ALL SELECT 'VOLKSWAGEN', 'Crafter', 'Van'
  UNION ALL SELECT 'VOLKSWAGEN', 'Eos', 'Convertible'
  UNION ALL SELECT 'VOLKSWAGEN', 'Golf', 'Hatchback'
  UNION ALL SELECT 'VOLKSWAGEN', 'ID.3', 'Hatchback'
  UNION ALL SELECT 'VOLKSWAGEN', 'ID.4', 'SUV'
  UNION ALL SELECT 'VOLKSWAGEN', 'ID.5', 'SUV'
  UNION ALL SELECT 'VOLKSWAGEN', 'ID.7', 'Sedan'
  UNION ALL SELECT 'VOLKSWAGEN', 'ID.Buzz', 'Minivan'
  UNION ALL SELECT 'VOLKSWAGEN', 'Jetta', 'Sedan'
  UNION ALL SELECT 'VOLKSWAGEN', 'Multivan', 'Minivan'
  UNION ALL SELECT 'VOLKSWAGEN', 'Passat', 'Sedan'
  UNION ALL SELECT 'VOLKSWAGEN', 'Polo', 'Hatchback'
  UNION ALL SELECT 'VOLKSWAGEN', 'Scirocco', 'Coupe'
  UNION ALL SELECT 'VOLKSWAGEN', 'T-Cross', 'SUV'
  UNION ALL SELECT 'VOLKSWAGEN', 'T-Roc', 'SUV'
  UNION ALL SELECT 'VOLKSWAGEN', 'Taigo', 'SUV'
  UNION ALL SELECT 'VOLKSWAGEN', 'Tayron', 'SUV'
  UNION ALL SELECT 'VOLKSWAGEN', 'Tiguan', 'SUV'
  UNION ALL SELECT 'VOLKSWAGEN', 'Touareg', 'SUV'
  UNION ALL SELECT 'VOLKSWAGEN', 'Touran', 'Minivan'
  UNION ALL SELECT 'VOLKSWAGEN', 'Transporter', 'Van'
  UNION ALL SELECT 'VOLKSWAGEN', 'Up!', 'Hatchback'
  -- VOLVO (18)
  UNION ALL SELECT 'VOLVO', 'C30', 'Hatchback'
  UNION ALL SELECT 'VOLVO', 'C40', 'SUV'
  UNION ALL SELECT 'VOLVO', 'EC40', 'SUV'
  UNION ALL SELECT 'VOLVO', 'EX30', 'SUV'
  UNION ALL SELECT 'VOLVO', 'EX40', 'SUV'
  UNION ALL SELECT 'VOLVO', 'EX90', 'SUV'
  UNION ALL SELECT 'VOLVO', 'S40', 'Sedan'
  UNION ALL SELECT 'VOLVO', 'S60', 'Sedan'
  UNION ALL SELECT 'VOLVO', 'S80', 'Sedan'
  UNION ALL SELECT 'VOLVO', 'S90', 'Sedan'
  UNION ALL SELECT 'VOLVO', 'V40', 'Hatchback'
  UNION ALL SELECT 'VOLVO', 'V50', 'Wagon'
  UNION ALL SELECT 'VOLVO', 'V60', 'Wagon'
  UNION ALL SELECT 'VOLVO', 'V70', 'Wagon'
  UNION ALL SELECT 'VOLVO', 'XC40', 'SUV'
  UNION ALL SELECT 'VOLVO', 'XC60', 'SUV'
  UNION ALL SELECT 'VOLVO', 'XC70', 'Wagon'
  UNION ALL SELECT 'VOLVO', 'XC90', 'SUV'
  -- VOYAH (3)
  UNION ALL SELECT 'VOYAH', 'Courage', 'SUV'
  UNION ALL SELECT 'VOYAH', 'Dream', 'Minivan'
  UNION ALL SELECT 'VOYAH', 'Free', 'SUV'
  -- WEY (2)
  UNION ALL SELECT 'WEY', 'Coffee 01', 'SUV'
  UNION ALL SELECT 'WEY', 'Coffee 02', 'SUV'
  -- XPENG (4)
  UNION ALL SELECT 'XPENG', 'G6', 'SUV'
  UNION ALL SELECT 'XPENG', 'G9', 'SUV'
  UNION ALL SELECT 'XPENG', 'P7', 'Sedan'
  UNION ALL SELECT 'XPENG', 'X9', 'Minivan'
  -- ZEEKR (4)
  UNION ALL SELECT 'ZEEKR', '001', 'SUV'
  UNION ALL SELECT 'ZEEKR', '7GT', 'SUV'
  UNION ALL SELECT 'ZEEKR', '7X', 'SUV'
  UNION ALL SELECT 'ZEEKR', 'X', 'SUV'
) s
JOIN carbrands b ON b.brandName = s.brandName
JOIN cartypes  t ON t.carTypeName = s.carTypeName
WHERE NOT EXISTS (
  SELECT 1 FROM carmodels m
  WHERE m.brandId = b.brandId AND m.modelName = s.modelName
);

COMMIT;

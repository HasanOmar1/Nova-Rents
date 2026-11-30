/** Shared backend utility for valids operations.
 * Normalizes, validates, or transforms values for the surrounding domain. */
const STATUS_CODE = require("../constants/statusCodes");
const {
  checkValidName,
  checkValidEmail,
  checkValidPassword,
  checkValidPhoneIL,
} = require("./Valids");
const { clearFailedUploads } = require("./handleUploads");

/** Sends validation error.
 * Accepts res, code, and message; returns the resulting JSON error response. */
function sendValidationError(res, code, message) {
  res.status(code).json({ message });
  return false;
}

/** Validates required register fields.
 * Accepts body and res; returns the validation or boolean result. */
function validateRequiredRegisterFields(body, res) {
  const { firstName, lastName, email, password, phone, birthDate } = body;
  if (!firstName || !lastName || !email || !password || !phone || !birthDate) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Missing required fields",
    );
  }
  return true;
}
/** Validates required rental fields.
 * Accepts body and res; returns the validation or boolean result. */
function validateRequiredRentalFields(body, res) {
  const { licensePlate, startDate, endDate } = body;
  if (!licensePlate || !startDate || !endDate) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Missing required fields",
    );
  }
  return true;
}

/** Validates register input formats.
 * Accepts body and res; returns the validation or boolean result. */
function validateRegisterInputFormats(body, res) {
  const { firstName, lastName, email, password, phone } = body;

  if (!checkValidName(firstName)) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Invalid first name. It should be 2-30 characters long and contain only letters, numbers, and underscores.",
    );
  }
  if (!checkValidName(lastName)) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Invalid last name. It should be 2-30 characters long and contain only letters, numbers, and underscores.",
    );
  }
  if (!checkValidEmail(email)) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Invalid email format.",
    );
  }
  if (!checkValidPassword(password)) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Invalid password. It should be 3-20 characters long and include uppercase letters, lowercase letters, and numbers.",
    );
  }
  if (!checkValidPhoneIL(phone)) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Invalid phone number format.",
    );
  }
  return true;
}

/** Validates login fields.
 * Accepts email, password, and res; returns the validation or boolean result. */
function validateLoginFields(email, password, res) {
  if (!email || !password) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Email and password are required",
    );
  }
  return true;
}

/** Validates update input formats.
 * Accepts body and res; returns the validation or boolean result. */
function validateUpdateInputFormats(body, res) {
  const { firstName, lastName, newEmail, password, phone } = body;

  // Only validate if the field was actually sent in the request
  if (firstName !== undefined && !checkValidName(firstName)) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Invalid first name. It should be 2-30 characters long and contain only letters, numbers, and underscores.",
    );
  }
  if (lastName !== undefined && !checkValidName(lastName)) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Invalid last name. It should be 2-30 characters long and contain only letters, numbers, and underscores.",
    );
  }
  if (newEmail !== undefined && !checkValidEmail(newEmail)) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Invalid email format.",
    );
  }
  if (password !== undefined && !checkValidPassword(password)) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Invalid password. It should be 3-8 characters long and include uppercase letters, lowercase letters, and numbers.",
    );
  }
  if (phone !== undefined && !checkValidPhoneIL(phone)) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Invalid phone number format.",
    );
  }

  return true;
}

/** Validates authenticated user.
 * Accepts req, res, and message; returns a response or delegates to the next middleware. */
function validateAuthenticatedUser(req, res, message) {
  if (!req.session?.user) {
    return sendValidationError(res, STATUS_CODE.UNAUTHORIZED, message);
  }
  return true;
}

/** Validates email in body.
 * Accepts email and res; returns the validation or boolean result. */
function validateEmailInBody(email, res) {
  if (!email) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Email is required in the request body",
    );
  }
  return true;
}

/** Validates and normalize vehicle create.
 * Accepts req and res; returns a response or delegates to the next middleware. */
function validateAndNormalizeVehicleCreate(req, res) {
  /** Clears failed uploads and sends a validation-error response.
   * Accepts status and msg; returns the HTTP error response. */
  const handleError = (status, msg) => {
    clearFailedUploads(req.files);
    return sendValidationError(res, status, msg);
  };

  if (!req.session?.user) {
    return handleError(
      STATUS_CODE.UNAUTHORIZED,
      "You must be logged in to perform this action.",
    );
  }

  const { userId } = req.session.user;
  const {
    licensePlate,
    modelId,
    fuelType,
    transmission,
    expirationDate,
    year,
    km,
    address,
    price,
    color,
    details,
    seats,
  } = req.body;

  const uploadedFiles = req.files;

  if (!uploadedFiles || uploadedFiles.length === 0) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "At least one vehicle image is required.",
    );
  }

  if (
    licensePlate == null ||
    !fuelType ||
    !transmission ||
    !expirationDate ||
    year == null ||
    km == null ||
    !address ||
    price == null ||
    !color ||
    modelId == null ||
    !details ||
    seats == null
  ) {
    return handleError(STATUS_CODE.BAD_REQUEST, "All fields are required.");
  }

  const imageFilenames = uploadedFiles.map(
    /** Transforms one collection item for the surrounding mapping operation.
     * Accepts file; returns the transformed collection value. */
    (file) => file.filename,
  );
  const imageJsonString = JSON.stringify(imageFilenames);

  const plateString = String(licensePlate).trim();
  if (!/^\d+$/.test(plateString)) {
    return handleError(
      STATUS_CODE.BAD_REQUEST,
      "License plate must contain numbers only.",
    );
  }
  if (plateString.length < 7 || plateString.length > 8) {
    return handleError(
      STATUS_CODE.BAD_REQUEST,
      "Enter a valid Israeli license plate (7 or 8 digits).",
    );
  }

  if (Number.isNaN(Number(year)))
    return handleError(STATUS_CODE.BAD_REQUEST, "Year must be a number.");
  if (Number.isNaN(Number(km)))
    return handleError(STATUS_CODE.BAD_REQUEST, "KM must be a number.");
  if (Number.isNaN(Number(price)))
    return handleError(STATUS_CODE.BAD_REQUEST, "Price must be a number.");
  if (Number.isNaN(Number(seats)))
    return handleError(STATUS_CODE.BAD_REQUEST, "Seats must be a number.");

  const yearNum = Number(year);
  const kmNum = Number(km);
  const priceNum = Number(price);
  const seatsNum = Number(seats);
  const currentYear = new Date().getFullYear();

  if (yearNum < 1900 || yearNum > currentYear + 1) {
    return handleError(
      STATUS_CODE.BAD_REQUEST,
      `Enter a valid year between 1900 and ${currentYear + 1}`,
    );
  }
  if (kmNum < 0 || priceNum < 0) {
    return handleError(
      STATUS_CODE.BAD_REQUEST,
      "Kilometers and Price cannot be negative.",
    );
  }
  if (seatsNum < 1 || seatsNum > 15) {
    return handleError(
      STATUS_CODE.BAD_REQUEST,
      "Seats must be between 1 and 15.",
    );
  }

  const pickup = validateExactPickupFields(req.body, res);
  if (!pickup) return null;

  return {
    userId,
    vehicle: {
      licensePlate: Number.parseInt(plateString, 10),
      fuelType,
      transmission,
      expirationDate,
      year: yearNum,
      km: kmNum,
      address,
      price: Number(priceNum),
      color,
      modelId,
      details,
      seats: seatsNum,
      image: imageJsonString,
      ...pickup,
    },
  };
}

/** Validates exact pickup fields.
 * Accepts body and res; returns the validation or boolean result. */
function validateExactPickupFields(body, res) {
  const exactPickupAddress = String(body.exactPickupAddress || "").trim();
  const pickupInstructionsRaw = body.pickupInstructions;
  const pickupInstructions =
    pickupInstructionsRaw == null || String(pickupInstructionsRaw).trim() === ""
      ? null
      : String(pickupInstructionsRaw).trim();
  const googlePlaceIdRaw = body.googlePlaceId;
  const googlePlaceId =
    googlePlaceIdRaw == null || String(googlePlaceIdRaw).trim() === ""
      ? null
      : String(googlePlaceIdRaw).trim();

  const lat = Number(body.pickupLatitude);
  const lng = Number(body.pickupLongitude);

  if (!exactPickupAddress) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Exact pickup address is required.",
    );
  }
  if (exactPickupAddress.length > 500) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Exact pickup address must be at most 500 characters.",
    );
  }
  if (Number.isNaN(lat) || lat < -90 || lat > 90) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Pickup latitude must be a number between -90 and 90.",
    );
  }
  if (Number.isNaN(lng) || lng < -180 || lng > 180) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Pickup longitude must be a number between -180 and 180.",
    );
  }
  if (pickupInstructions && pickupInstructions.length > 500) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Pickup instructions must be at most 500 characters.",
    );
  }
  if (googlePlaceId && googlePlaceId.length > 255) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Google Place ID must be at most 255 characters.",
    );
  }

  return {
    exactPickupAddress,
    pickupLatitude: lat,
    pickupLongitude: lng,
    pickupInstructions,
    googlePlaceId,
  };
}

/** Validates and merge vehicle update.
 * Accepts existingVehicle, body, req, and res; returns a response or delegates to the next middleware. */
function validateAndMergeVehicleUpdate(existingVehicle, body, req, res) {
  if (
    !validateAuthenticatedUser(
      req,
      res,
      "You must be logged in to perform this action.",
    )
  ) {
    return null;
  }

  let imageToSave = existingVehicle.image;
  if (req.files && req.files.length > 0) {
    const imageFilenames = req.files.map(
      /** Transforms one collection item for the surrounding mapping operation.
       * Accepts file; returns the transformed collection value. */
      (file) => file.filename,
    );
    imageToSave = JSON.stringify(imageFilenames);
  }

  const pickup = validateExactPickupFields(
    {
      exactPickupAddress:
        body.exactPickupAddress ?? existingVehicle.exactPickupAddress,
      pickupLatitude: body.pickupLatitude ?? existingVehicle.pickupLatitude,
      pickupLongitude: body.pickupLongitude ?? existingVehicle.pickupLongitude,
      pickupInstructions:
        body.pickupInstructions ?? existingVehicle.pickupInstructions,
      googlePlaceId: body.googlePlaceId ?? existingVehicle.googlePlaceId,
    },
    res,
  );
  if (!pickup) return null;

  const merged = {
    modelId: body.modelId ?? existingVehicle.modelId,
    fuelType: body.fuelType ?? existingVehicle.fuelType,
    transmission: body.transmission ?? existingVehicle.transmission,
    expirationDate: body.expirationDate ?? existingVehicle.expirationDate,
    image: imageToSave,
    year: body.year ?? existingVehicle.year,
    km: body.km ?? existingVehicle.km,
    address: body.address ?? existingVehicle.address,
    price: body.price ?? existingVehicle.price,
    color: body.color ?? existingVehicle.color,
    status: body.status ?? existingVehicle.status,
    details: body.details ?? existingVehicle.details,
    seats: body.seats ?? existingVehicle.seats,
    ...pickup,
  };

  if (
    merged.modelId == null ||
    !merged.fuelType ||
    !merged.transmission ||
    !merged.expirationDate ||
    !merged.image ||
    merged.year == null ||
    merged.km == null ||
    !merged.address ||
    merged.price == null ||
    !merged.color ||
    !merged.status ||
    !merged.details ||
    merged.seats == null
  ) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "All fields are required.",
    );
  }

  const yearNum = Number(merged.year);
  const kmNum = Number(merged.km);
  const priceNum = Number(merged.price);
  const seatsNum = Number(merged.seats);
  const currentYear = new Date().getFullYear();

  if (Number.isNaN(yearNum))
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Year must be a number.",
    );
  if (Number.isNaN(kmNum))
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "KM must be a number.",
    );
  if (Number.isNaN(priceNum))
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Price must be a number.",
    );
  if (Number.isNaN(seatsNum))
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Seats must be a number.",
    );

  if (yearNum < 1900 || yearNum > currentYear + 1) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      `Enter a valid year between 1900 and ${currentYear + 1}`,
    );
  }
  if (kmNum < 0 || priceNum < 0) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Kilometers and Price cannot be negative.",
    );
  }
  if (seatsNum < 1 || seatsNum > 15) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Seats must be between 1 and 15.",
    );
  }

  return {
    ...merged,
    year: yearNum,
    km: kmNum,
    price: priceNum,
    seats: seatsNum,
  };
}

/** Validates complaint fields.
 * Accepts body and res; returns the validation or boolean result. */
function validateComplaintFields(body, res) {
  const { complaintType, title, description, rentalId } = body;

  if (
    !complaintType ||
    typeof title !== "string" ||
    typeof description !== "string" ||
    !title.trim() ||
    !description.trim()
  ) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "complaintType, title, and description are required",
    );
  }

  if (title.length > 100) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Complaint title must be at most 100 characters",
    );
  }

  if (description.length > 1000) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "Complaint description must be at most 1000 characters",
    );
  }

  if (!["vehicle", "owner"].includes(complaintType)) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "complaintType must be 'vehicle' or 'owner'",
    );
  }

  const parsedRentalId = Number(rentalId);
  if (!Number.isInteger(parsedRentalId) || parsedRentalId <= 0) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "rentalId is required and must be a positive integer",
    );
  }

  if (complaintType === "vehicle" && !body.vehicleLicensePlate) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "vehicleLicensePlate is required for vehicle complaints",
    );
  }

  if (complaintType === "owner" && !body.ownerEmail && !body.ownerId) {
    return sendValidationError(
      res,
      STATUS_CODE.BAD_REQUEST,
      "ownerEmail or ownerId is required for owner complaints",
    );
  }

  return true;
}

module.exports = {
  validateRequiredRegisterFields,
  validateRegisterInputFormats,
  validateLoginFields,
  validateAuthenticatedUser,
  validateEmailInBody,
  validateAndNormalizeVehicleCreate,
  validateAndMergeVehicleUpdate,
  validateUpdateInputFormats,
  validateRequiredRentalFields,
  validateComplaintFields,
};

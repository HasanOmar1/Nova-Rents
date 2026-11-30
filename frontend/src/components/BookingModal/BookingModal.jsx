// Defines the Booking Modal React component and its supporting UI behavior.
// It converts supplied props and shared state into the rendered interface.
import { useEffect, useState } from "react";
import axios from "axios";
import DatePicker from "react-datepicker";
import "react-datepicker/dist/react-datepicker.css";
import styles from "./BookingModal.module.css";
import { useRentContext } from "../../context/RentContext";
import { formatDateForInput } from "../../utils/dateFormat";
import AsyncButton from "../AsyncButton/AsyncButton";
import { useModalDialog } from "../../hooks/useModalDialog";

// Renders the Booking Modal interface.
// Accepts an options object and returns rendered JSX.
const BookingModal = ({ isOpen, onClose, vehicle }) => {
  const dialogRef = useModalDialog(isOpen);
  const {
    rentVehicle,
    rentVehResponse,
    bookedRanges,
    fetchBookedDates,
    dateError,
    setDateError,
  } = useRentContext();

  const [startDate, setStartDate] = useState(null);
  const [endDate, setEndDate] = useState(null);
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [vatRate, setVatRate] = useState(0.18);

  // --- SMART DATE CALCULATION ---
  // Finds the first available date that isn't inside the bookedRanges

  // Finds first available date in the available data.
  // Takes no arguments and returns the computed result.
  const findFirstAvailableDate = () => {
    let checkDate = new Date();
    checkDate.setDate(checkDate.getDate() + 1); // Start by checking tomorrow
    checkDate.setHours(0, 0, 0, 0);

    let isAvailable = false;

    while (!isAvailable) {
      const timeToCheck = checkDate.getTime();

      // Look for any overlap
      const collision = bookedRanges.find(
        // Tests whether one collection entry is the requested match.
        // Accepts range and returns a Boolean match result.
        (range) => {
          const rStart = new Date(range.startDate).setHours(0, 0, 0, 0);
          const rEnd = new Date(range.endDate).setHours(0, 0, 0, 0);
          return timeToCheck >= rStart && timeToCheck <= rEnd;
        });

      if (collision) {
        // If it collides, bump forward 1 day and loop again
        checkDate.setDate(checkDate.getDate() + 1);
      } else {
        // Found a free day!
        isAvailable = true;
      }
    }
    return checkDate;
  };

  // Run the smart date calculation whenever the modal opens or the booked dates change
  useEffect(
    // Synchronizes the component with an external effect after rendering.
    // Takes no arguments and returns an optional cleanup function.
    () => {
      if (isOpen) {
        const firstAvailable = findFirstAvailableDate();

        const nextDay = new Date(firstAvailable);
        nextDay.setDate(nextDay.getDate() + 1);

        setStartDate(firstAvailable);
        setEndDate(nextDay);
        setDateError(""); // Clear old errors
      }
    }, [isOpen, bookedRanges]);

  useEffect(
    /* Loads the backend VAT rate when the booking modal opens.
     * It accepts no arguments and returns an optional cleanup function. */
    () => {
      if (!isOpen) return undefined;
      let cancelled = false;

      axios
        .get("/rentals/vat-rate")
        .then((response) => {
          const nextRate = Number(response?.data?.vatRate);
          if (!cancelled && Number.isFinite(nextRate) && nextRate > 0) {
            setVatRate(nextRate);
          }
        })
        .catch(() => {
          // Keep the last known / fallback rate if the endpoint is unavailable.
        });

      return () => {
        cancelled = true;
      };
    },
    [isOpen],
  );

  // Format database dates for react-datepicker
  const excludedIntervals = bookedRanges.map(
    // Transforms one collection entry for the resulting list.
    // Accepts range and returns the mapped entry.
    (range) => ({
    start: new Date(range.startDate),
    end: new Date(range.endDate),
  }));

  // Estimate prices for display; backend recalculates the authoritative total.
  const roundMoney = (value) =>
    Math.round((Number(value) + Number.EPSILON) * 100) / 100;
  const dailyRate = roundMoney(
    vehicle.price && typeof vehicle.price === "string"
      ? parseFloat(vehicle.price.split("/")[0])
      : parseFloat(vehicle.price || 0),
  );
  const totalDays =
    startDate && endDate
      ? Math.ceil(
          (endDate.getTime() - startDate.getTime()) / (1000 * 60 * 60 * 24),
        )
      : 0;
  const subtotal = roundMoney(dailyRate * Math.max(0, totalDays));
  const vat = roundMoney(subtotal * vatRate);
  const totalWithVat = roundMoney(subtotal + vat);
  const vatPercentLabel = Number((vatRate * 100).toFixed(2));

  // Handles start date change for the surrounding interface.
  // Accepts date and returns nothing.
  const handleStartDateChange = (date) => {
    setStartDate(date);
    // Push end date forward if start date passes it
    if (endDate <= date) {
      const nextDay = new Date(date);
      nextDay.setDate(nextDay.getDate() + 1);
      setEndDate(nextDay);
    }
  };

  // Handles form submit for the surrounding interface.
  // Accepts e and returns a promise for the operation result.
  const handleFormSubmit = async (e) => {
    e.preventDefault();
    setDateError("");

    if (totalDays <= 0) {
      setDateError("Rental must be at least 1 day.");
      return;
    }

    const bookingPayload = {
      licensePlate: vehicle.licensePlate,
      startDate: formatDateForInput(startDate),
      endDate: formatDateForInput(endDate),
    };

    setIsSubmitting(true);
    const isSuccess = await rentVehicle(bookingPayload);

    // --- 3. INSTANT RE-FETCH ON SUCCESS ---
    if (isSuccess?.success) {
      await fetchBookedDates(vehicle.licensePlate); // This updates the grayed-out dates immediately!

      // Close the modal shortly after success
      setTimeout(
        // Runs delayed work after the configured timeout elapses.
        // Takes no arguments and returns nothing.
        () => {
          onClose();
        }, 500);
    }
    setIsSubmitting(false);
  };

  return (
    <dialog ref={dialogRef} className={styles.BookingModal} onClose={onClose}>
      <div className={styles.header}>
        <h2>Book {vehicle.vehName}</h2>
        <p>Select your preferred rental timelines below.</p>
        <button
          type="button"
          className={styles.closeModalBtn}
          onClick={onClose}
        >
          ×
        </button>
      </div>

      <form onSubmit={handleFormSubmit}>
        {rentVehResponse && (
          <p className={styles.successMsg}>{rentVehResponse}</p>
        )}
        {dateError && <p className={styles.errorMsg}>{dateError}</p>}

        <div className={styles.ownerInfoContainer}>
          <p className={styles.msg}>Rental contract with</p>
          <p>
            {vehicle.ownerFirstName} {vehicle.ownerLastName} —{" "}
            {vehicle.ownerPhone}
          </p>
        </div>

        <div className={styles.allDatesContainer}>
          <div className={styles.datesContainer}>
            <label>Start Date</label>
            <DatePicker
              selected={startDate}
              onChange={handleStartDateChange}
              selectsStart
              startDate={startDate}
              endDate={endDate}
              minDate={new Date(new Date().setDate(new Date().getDate() + 1))} // Absolute min is tomorrow
              excludeDateIntervals={excludedIntervals}
              dateFormat="dd/MM/yyyy"
              className={styles.datePickerInput}
              required
            />
          </div>

          <div className={styles.datesContainer}>
            <label>End Date</label>
            <DatePicker
              selected={endDate}
              onChange={
                // Handles the component's change event.
                // Accepts date and returns the handler result.
                (date) => setEndDate(date)}
              selectsEnd
              startDate={startDate}
              endDate={endDate}
              minDate={
                startDate
                  ? new Date(startDate.getTime() + 86400000)
                  : new Date()
              } // Min is 1 day after start
              excludeDateIntervals={excludedIntervals}
              dateFormat="dd/MM/yyyy"
              className={styles.datePickerInput}
              required
            />
          </div>
        </div>

        {totalDays > 0 && (
          <div className={styles.priceBreakdown}>
            <div className={styles.priceRow}>
              <p className={styles.label}>Daily base price</p>
              <p className={styles.value}>${dailyRate.toFixed(2)}</p>
            </div>
            <div className={styles.priceRow}>
              <p className={styles.label}>Rental days</p>
              <p className={styles.value}>{totalDays}</p>
            </div>
            <div className={styles.priceRow}>
              <p className={styles.label}>Subtotal</p>
              <p className={styles.value}>${subtotal.toFixed(2)}</p>
            </div>
            <div className={styles.priceRow}>
              <p className={styles.label}>VAT ({vatPercentLabel}%)</p>
              <p className={styles.value}>${vat.toFixed(2)}</p>
            </div>
            <hr className={styles.divider} />
            <div className={`${styles.priceRow} ${styles.totalRow}`}>
              <p>Total including VAT</p>
              <p>${totalWithVat.toFixed(2)}</p>
            </div>
          </div>
        )}

        <div className={styles.actions}>
          <button type="button" className={styles.cancelBtn} onClick={onClose}>
            Cancel
          </button>
          <AsyncButton
            type="submit"
            className={styles.submitBtn}
            loading={isSubmitting}
            loadingText="Booking..."
          >
            Confirm Booking
          </AsyncButton>
        </div>
      </form>
    </dialog>
  );
};

export default BookingModal;

// Combines vehicle listings with an interactive location map.
// It takes no props and returns the paginated map-view page.
import { useEffect, useMemo, useRef, useState } from "react";
import styles from "./Map.module.css";
import { Link } from "react-router-dom";
import { Crosshair, MapPin, RotateCcw, Search, X } from "lucide-react";
import GoogleMapEmbed from "../../../components/GoogleMapEmbed/GoogleMapEmbed";
import MapVehiclesCards from "../../../components/MapVehiclesCards/MapVehiclesCards";
import { useVehicleContext } from "../../../context/VehicleContext";
import { useGovApisContext } from "../../../context/GovApisContext";
import { parseImgs } from "../../../utils/parseImgs";
import Pagination from "../../../components/Pagination/Pagination";
import { usePagination } from "../../../hooks/usePagination";
import { useDebouncedValue } from "../../../hooks/useDebouncedValue";

// Normalizes place names for bilingual city matching (apostrophes, case, spaces).
// Accepts a place name and returns a comparable string.
const normalizePlaceName = (value) =>
  String(value || "")
    .toLowerCase()
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/[''`ʼʹ＇]/g, "")
    .replace(/\s+/g, " ")
    .trim();

// Collects Hebrew/English locality aliases that match a typed or selected city label.
// Accepts a label and cities list and returns unique alias strings for SQL matching.
const getLocationFilterAliases = (label, cities) => {
  const trimmed = String(label || "").trim();
  if (!trimmed) return [];

  const normalized = normalizePlaceName(trimmed);
  const aliases = new Set([trimmed]);

  for (const city of cities || []) {
    const hebrewName = city?.name?.trim();
    const englishName = city?.nameEn?.trim();
    const hebrewNorm = normalizePlaceName(hebrewName);
    const englishNorm = normalizePlaceName(englishName);

    if (hebrewNorm === normalized || englishNorm === normalized) {
      if (hebrewName) aliases.add(hebrewName);
      if (englishName) {
        aliases.add(englishName);
        const withoutMarks = englishName.replace(/[''`ʼʹ＇]/g, "");
        if (withoutMarks && withoutMarks !== englishName) {
          aliases.add(withoutMarks);
        }
      }
    }
  }

  return [...aliases].slice(0, 5);
};

// Resolves a city/area label from browser coordinates via Nominatim.
// Accepts latitude and longitude and returns a promise for a place name or "".
const getAreaNameFromCoordinates = async (latitude, longitude) => {
  const url =
    `https://nominatim.openstreetmap.org/reverse?format=json&lat=${encodeURIComponent(latitude)}` +
    `&lon=${encodeURIComponent(longitude)}&zoom=12&addressdetails=1`;
  const response = await fetch(url, {
    headers: { Accept: "application/json" },
  });
  if (!response.ok) throw new Error("Could not resolve your area name.");
  const data = await response.json();
  const address = data?.address || {};
  return (
    address.city ||
    address.town ||
    address.village ||
    address.municipality ||
    address.suburb ||
    address.county ||
    address.state ||
    ""
  );
};

// Loads vehicles and renders their selectable locations beside a map.
// It takes no props and returns the vehicle map page JSX.
const Map = () => {
  const {
    allVehicles,
    getAllVehicles,
    allVehPagination,
    availableFilters,
  } = useVehicleContext();
  const { getCities, cities, isLoading: isLoadingCities } = useGovApisContext();
  const { currentPage, nextPage, previousPage, resetPage } = usePagination({
    totalPages: allVehPagination?.totalPages,
  });

  const [locationSearch, setLocationSearch] = useState("");
  const debouncedLocationSearch = useDebouncedValue(locationSearch, 350);
  const [mapQuery, setMapQuery] = useState("Israel");
  const [activePlate, setActivePlate] = useState(null);
  const [isLocating, setIsLocating] = useState(false);
  const [isLoading, setIsLoading] = useState(true);
  const [locationFilterSource, setLocationFilterSource] = useState(null);
  const [locationMessage, setLocationMessage] = useState("");
  const [showLocationSuggestions, setShowLocationSuggestions] = useState(false);
  const [highlightedSuggestion, setHighlightedSuggestion] = useState(-1);
  const blurCloseTimerRef = useRef(null);

  const activeLocationLabel = String(debouncedLocationSearch || "").trim();
  const locationFilterParam = useMemo(
    /* Builds a bilingual location query for the public vehicles endpoint.
     * It accepts no arguments and returns a pipe-joined alias string. */
    () => getLocationFilterAliases(activeLocationLabel, cities).join("|"),
    [activeLocationLabel, cities],
  );

  useEffect(
    /* Loads Israeli locality names once for city autocomplete suggestions.
     * It accepts no arguments and returns undefined. */
    () => {
      if (!cities || cities.length === 0) {
        getCities();
      }
    },
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [],
  );

  useEffect(
    /* Clears the delayed blur timer when the map page unmounts.
     * It accepts no arguments and returns a cleanup function. */
    () => () => {
      if (blurCloseTimerRef.current) {
        clearTimeout(blurCloseTimerRef.current);
      }
    },
    [],
  );

  const locationSuggestions = useMemo(
    /* Builds city/area suggestions from vehicle locations and gov localities.
     * It accepts no arguments and returns a capped suggestion list. */
    () => {
      const query = String(locationSearch || "").trim().toLowerCase();
      if (query.length < 1) return [];

      const matchesQuery = (value) =>
        normalizePlaceName(value).includes(normalizePlaceName(query));

      const vehicleLocations = [
        ...new Set(
          (availableFilters?.locations || []).filter(
            /* Keeps public vehicle addresses that match the typed query.
             * It accepts location and returns a boolean. */
            (location) => matchesQuery(location),
          ),
        ),
      ];

      const cityNames = [];
      for (const city of cities || []) {
        const englishName = city?.nameEn?.trim();
        const hebrewName = city?.name?.trim();
        if (englishName && matchesQuery(englishName)) {
          cityNames.push(englishName);
        }
        if (
          hebrewName &&
          matchesQuery(hebrewName) &&
          normalizePlaceName(hebrewName) !== normalizePlaceName(englishName)
        ) {
          cityNames.push(hebrewName);
        }
      }

      const seen = new Set();
      const suggestions = [];
      for (const name of [...vehicleLocations, ...cityNames]) {
        const key = normalizePlaceName(name);
        if (!key || seen.has(key)) continue;
        seen.add(key);
        suggestions.push(name);
        if (suggestions.length >= 8) break;
      }
      return suggestions;
    },
    [locationSearch, availableFilters?.locations, cities],
  );

  useEffect(
    /* Fetches publicly eligible vehicles for the active city filter and page.
     * It accepts no arguments and returns an optional cleanup function. */
    () => {
      let cancelled = false;
      const filters = {
        location: locationFilterParam,
      };

      setIsLoading(true);
      Promise.resolve(getAllVehicles(filters, currentPage)).finally(
        /* Clears the loading flag after the vehicle request settles.
         * It accepts no arguments and returns undefined. */
        () => {
          if (!cancelled) setIsLoading(false);
        },
      );

      return () => {
        cancelled = true;
      };
    },
    [locationFilterParam, currentPage, getAllVehicles],
  );

  useEffect(
    /* Keeps map selection synchronized when filtered results change.
     * It accepts no arguments and returns undefined. */
    () => {
      if (!allVehicles?.length) {
        setActivePlate(null);
        if (activeLocationLabel) {
          setMapQuery(`${activeLocationLabel}, Israel`);
        }
        return;
      }

      setActivePlate(
        /* Chooses a plate that still exists in the latest result page.
         * It accepts currentPlate and returns the next selected plate. */
        (currentPlate) => {
          const stillVisible = allVehicles.some(
            /* Tests whether the selected plate is still in the current results.
             * It accepts veh and returns a boolean. */
            (veh) => veh.licensePlate === currentPlate,
          );
          if (stillVisible) return currentPlate;

          const nextVehicle = allVehicles[0];
          setMapQuery(`${nextVehicle.address}, Israel`);
          return nextVehicle.licensePlate;
        },
      );
    },
    [allVehicles, activeLocationLabel],
  );

  // Selects a vehicle and updates the map query to its public address.
  // It accepts a vehicle object and returns undefined.
  const handleCardClick = (veh) => {
    setMapQuery(`${veh.address}, Israel`);
    setActivePlate(veh.licensePlate);
  };

  // Updates the location search text and resets pagination.
  // It accepts an input event and returns undefined.
  const handleLocationSearch = (event) => {
    setLocationSearch(event.target.value);
    setLocationFilterSource("search");
    setLocationMessage("");
    setShowLocationSuggestions(true);
    setHighlightedSuggestion(-1);
    resetPage();
  };

  // Applies a selected city/area suggestion to the location filter.
  // It accepts suggestion text and returns undefined.
  const selectLocationSuggestion = (suggestion) => {
    const nextValue = String(suggestion || "").trim();
    if (!nextValue) return;
    setLocationSearch(nextValue);
    setLocationFilterSource("search");
    setLocationMessage("");
    setShowLocationSuggestions(false);
    setHighlightedSuggestion(-1);
    setMapQuery(`${nextValue}, Israel`);
    resetPage();
  };

  // Clears the city / nearby-area filter and resets the map.
  // It takes no arguments and returns undefined.
  const clearLocationSearch = () => {
    setLocationSearch("");
    setLocationFilterSource(null);
    setLocationMessage("");
    setShowLocationSuggestions(false);
    setHighlightedSuggestion(-1);
    setMapQuery("Israel");
    resetPage();
  };

  // Keeps the suggestion list open while the search input is focused.
  // It takes no arguments and returns undefined.
  const handleLocationFocus = () => {
    if (blurCloseTimerRef.current) {
      clearTimeout(blurCloseTimerRef.current);
      blurCloseTimerRef.current = null;
    }
    setShowLocationSuggestions(true);
  };

  // Closes suggestions shortly after blur so mouse selection can complete.
  // It takes no arguments and returns undefined.
  const handleLocationBlur = () => {
    blurCloseTimerRef.current = setTimeout(() => {
      setShowLocationSuggestions(false);
      setHighlightedSuggestion(-1);
    }, 150);
  };

  // Handles keyboard navigation inside the city autocomplete list.
  // It accepts a keyboard event and returns undefined.
  const handleLocationKeyDown = (event) => {
    if (!showLocationSuggestions) return;

    if (event.key === "ArrowDown") {
      event.preventDefault();
      if (locationSuggestions.length === 0) return;
      setHighlightedSuggestion((current) =>
        current < locationSuggestions.length - 1 ? current + 1 : 0,
      );
      return;
    }

    if (event.key === "ArrowUp") {
      event.preventDefault();
      if (locationSuggestions.length === 0) return;
      setHighlightedSuggestion((current) =>
        current > 0 ? current - 1 : locationSuggestions.length - 1,
      );
      return;
    }

    if (event.key === "Enter") {
      if (
        highlightedSuggestion >= 0 &&
        highlightedSuggestion < locationSuggestions.length
      ) {
        event.preventDefault();
        selectLocationSuggestion(locationSuggestions[highlightedSuggestion]);
      }
      return;
    }

    if (event.key === "Escape") {
      event.preventDefault();
      setShowLocationSuggestions(false);
      setHighlightedSuggestion(-1);
    }
  };

  // Requests browser location, centers the map, and filters by resolved locality.
  // Same-city filtering only — not geographic km-radius search.
  // It takes no arguments and returns undefined while async work updates state.
  const handleFindCarsNearMe = () => {
    setLocationMessage("");
    if (!("geolocation" in navigator)) {
      setLocationMessage("Location is not supported by your browser.");
      return;
    }

    setIsLocating(true);
    navigator.geolocation.getCurrentPosition(
      /* Handles a successful browser geolocation request.
       * It accepts position and returns a promise for area filtering. */
      async (position) => {
        const { latitude, longitude } = position.coords;
        setMapQuery(`${latitude},${longitude}`);
        setActivePlate(null);

        try {
          const areaName = await getAreaNameFromCoordinates(
            latitude,
            longitude,
          );
          if (areaName) {
            setLocationSearch(areaName);
            setLocationFilterSource("nearby");
            setShowLocationSuggestions(false);
            setHighlightedSuggestion(-1);
            setLocationMessage("");
            resetPage();
          } else {
            setLocationMessage(
              "Located you on the map, but no city name was found. Try searching by city.",
            );
          }
        } catch (error) {
          console.error("Error resolving area name:", error);
          setLocationMessage(
            "Located you on the map, but city lookup failed. Try searching by city.",
          );
        } finally {
          setIsLocating(false);
        }
      },
      /* Handles a failed browser geolocation request.
       * It accepts error and returns undefined. */
      (error) => {
        console.error("Error getting location:", error);
        setIsLocating(false);
        if (error?.code === error.PERMISSION_DENIED) {
          setLocationMessage(
            "Location permission was denied. You can still search by city.",
          );
        } else if (error?.code === error.TIMEOUT) {
          setLocationMessage(
            "Location request timed out. Try again or search by city.",
          );
        } else {
          setLocationMessage(
            "Could not get your location. Check browser permissions or search by city.",
          );
        }
      },
      { enableHighAccuracy: false, timeout: 12000, maximumAge: 60000 },
    );
  };

  const isLocationActive = Boolean(activeLocationLabel);

  const emptyMessage = isLoading
    ? "Loading vehicles..."
    : isLocationActive
      ? `No cars found in ${activeLocationLabel}.`
      : "No vehicles available right now.";

  const activeFilterLabel =
    locationFilterSource === "nearby" && activeLocationLabel
      ? `Cars in ${activeLocationLabel}`
      : isLocationActive
        ? `Cars in ${activeLocationLabel}`
        : "";

  return (
    <div className={`${styles.Map} page`}>
      <h1>Map View</h1>
      <div className={styles.btnsContainer}>
        <p>
          There are{" "}
          {allVehPagination?.totalVehicles ?? allVehicles?.length ?? 0}{" "}
          {isLocationActive ? "cars in this area" : "total vehicles"}.
        </p>

        <Link to={"/vehicles"} className={styles.vehiclesListBtn}>
          Vehicles List
        </Link>
      </div>

      <div className={styles.filterContainer}>
        <div className={styles.titleContainer}>
          <p>
            <MapPin size={28} className="icon" />
          </p>
          <p className={styles.title}>Find cars by location</p>
        </div>

        <p className={styles.filters}>
          Search a city or use your current location to see available cars
          nearby.
        </p>

        <div className={styles.searchRow}>
          <div className={styles.searchFieldWrap}>
            <label className={styles.searchField} htmlFor="map-location-search">
              <Search size={18} aria-hidden="true" />
              <input
                id="map-location-search"
                type="text"
                role="combobox"
                aria-expanded={showLocationSuggestions}
                aria-controls="map-location-suggestions"
                aria-autocomplete="list"
                aria-activedescendant={
                  highlightedSuggestion >= 0
                    ? `map-location-option-${highlightedSuggestion}`
                    : undefined
                }
                value={locationSearch}
                onChange={handleLocationSearch}
                onFocus={handleLocationFocus}
                onBlur={handleLocationBlur}
                onKeyDown={handleLocationKeyDown}
                placeholder="Search city or area"
                autoComplete="off"
              />
              {locationSearch && (
                <button
                  type="button"
                  className={styles.clearSearchBtn}
                  onClick={clearLocationSearch}
                  aria-label="Clear location search"
                  title="Clear location search"
                >
                  <X size={16} aria-hidden="true" />
                </button>
              )}
            </label>

            {showLocationSuggestions &&
              String(locationSearch || "").trim().length > 0 && (
                <ul
                  id="map-location-suggestions"
                  className={styles.suggestionsList}
                  role="listbox"
                  aria-label="City and area suggestions"
                >
                  {isLoadingCities && locationSuggestions.length === 0 ? (
                    <li className={styles.suggestionEmpty} role="presentation">
                      Loading cities...
                    </li>
                  ) : locationSuggestions.length > 0 ? (
                    locationSuggestions.map((suggestion, index) => (
                      <li
                        key={`${suggestion}-${index}`}
                        id={`map-location-option-${index}`}
                        role="option"
                        aria-selected={highlightedSuggestion === index}
                        className={`${styles.suggestionItem}${
                          highlightedSuggestion === index
                            ? ` ${styles.suggestionItemActive}`
                            : ""
                        }`}
                        onMouseDown={(event) => {
                          event.preventDefault();
                          selectLocationSuggestion(suggestion);
                        }}
                        onMouseEnter={() => setHighlightedSuggestion(index)}
                      >
                        <MapPin size={14} aria-hidden="true" />
                        <span>{suggestion}</span>
                      </li>
                    ))
                  ) : (
                    <li className={styles.suggestionEmpty} role="presentation">
                      No matching cities or areas
                    </li>
                  )}
                </ul>
              )}
          </div>

          <button
            type="button"
            onClick={handleFindCarsNearMe}
            disabled={isLocating}
            className={`${styles.vehiclesListBtn} ${styles.useLocationBtn}`}
          >
            <Crosshair size={20} className="icon" />
            {isLocating ? "Locating..." : "Find Cars Near Me"}
          </button>
        </div>

        {(activeFilterLabel || locationMessage) && (
          <div className={styles.locationBanner} role="status">
            {activeFilterLabel && (
              <p className={styles.activeLocationLabel}>
                <MapPin size={14} aria-hidden="true" />
                <strong>{activeFilterLabel}</strong>
              </p>
            )}
            {locationMessage && <p>{locationMessage}</p>}
            {isLocationActive && (
              <button
                type="button"
                className={styles.resetBtn}
                onClick={clearLocationSearch}
              >
                <RotateCcw size={14} />
                Clear
              </button>
            )}
          </div>
        )}
      </div>

      <div className={styles.mapAndDataContainer}>
        <div className={styles.left}>
          <GoogleMapEmbed query={mapQuery} title="Vehicle Location Map" />
        </div>

        <div className={styles.right}>
          <div className={styles.cardsListWrapper}>
            {allVehicles && allVehicles.length > 0 ? (
              allVehicles.map(
                /* Transforms each collection entry for the surrounding mapping.
                 * It accepts veh and returns the mapped value. */
                (veh) => {
                  const mappedVehicle = {
                    ...veh,
                    img: parseImgs(veh.image),
                    vehName: `${veh.brandName} ${veh.modelName}`,
                    location: veh.address,
                    type: veh.carTypeName,
                    ownerName: `${veh.ownerFirstName} ${veh.ownerLastName}`,
                  };

                  return (
                    <div
                      key={veh.licensePlate}
                      className={`${styles.cardWrapper} ${activePlate === veh.licensePlate ? styles.active : ""}`}
                      onClick={
                        /* Handles the click callback for this rendered control.
                         * It accepts no arguments and returns the delegated result. */
                        () => handleCardClick(veh)
                      }
                    >
                      <MapVehiclesCards veh={mappedVehicle} />
                    </div>
                  );
                },
              )
            ) : (
              <div className={styles.noVehicles}>
                <MapPin size={40} />
                <p>{emptyMessage}</p>
              </div>
            )}
          </div>

          {allVehPagination?.totalPages > 1 && (
            <div className={styles.paginationWrapper}>
              <Pagination
                currentPage={allVehPagination.currentPage}
                totalPages={allVehPagination.totalPages}
                handlePrevPage={previousPage}
                handleNextPage={nextPage}
                leftText={`Total Vehicles: ${allVehPagination.totalVehicles || 0}`}
              />
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default Map;

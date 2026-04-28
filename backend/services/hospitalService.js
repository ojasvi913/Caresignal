const NOMINATIM_API_URL = "https://nominatim.openstreetmap.org/search";

const toRadians = (degrees) => (degrees * Math.PI) / 180;

const calculateDistanceKm = (from, to) => {
  const earthRadiusKm = 6371;
  const latitudeDelta = toRadians(to.latitude - from.latitude);
  const longitudeDelta = toRadians(to.longitude - from.longitude);
  const originLatitude = toRadians(from.latitude);
  const destinationLatitude = toRadians(to.latitude);

  const a =
    Math.sin(latitudeDelta / 2) * Math.sin(latitudeDelta / 2) +
    Math.cos(originLatitude) *
      Math.cos(destinationLatitude) *
      Math.sin(longitudeDelta / 2) *
      Math.sin(longitudeDelta / 2);

  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return earthRadiusKm * c;
};

const formatDistance = (distanceKm) => {
  if (distanceKm < 1) {
    return `${Math.round(distanceKm * 1000)} m`;
  }

  return `${distanceKm.toFixed(1)} km`;
};

const buildDirectionsUrl = ({ fromLatitude, fromLongitude, toLatitude, toLongitude }) => {
  const route = `${fromLatitude},${fromLongitude};${toLatitude},${toLongitude}`;
  return `https://www.openstreetmap.org/directions?engine=fossgis_osrm_car&route=${encodeURIComponent(route)}`;
};

const buildSearchUrl = ({ latitude, longitude }) => {
  const latitudeOffset = 0.08;
  const longitudeOffset = 0.08;
  const left = longitude - longitudeOffset;
  const right = longitude + longitudeOffset;
  const top = latitude + latitudeOffset;
  const bottom = latitude - latitudeOffset;

  const url = new URL(NOMINATIM_API_URL);
  url.searchParams.set("q", "hospital");
  url.searchParams.set("format", "jsonv2");
  url.searchParams.set("limit", "10");
  url.searchParams.set("bounded", "1");
  url.searchParams.set("viewbox", `${left},${top},${right},${bottom}`);
  url.searchParams.set("addressdetails", "1");

  return url.toString();
};

const buildAddress = (address = {}) => {
  const parts = [
    address.road,
    address.suburb || address.neighbourhood,
    address.city || address.town || address.village,
    address.state,
    address.postcode
  ].filter(Boolean);

  return parts.length > 0 ? parts.join(", ") : "Address unavailable";
};

const findNearestHospital = async ({ latitude, longitude }) => {
  const response = await fetch(buildSearchUrl({ latitude, longitude }), {
    headers: {
      "User-Agent": "AI-Healthcare-Triage-Prototype/1.0"
    }
  });

  const rawText = await response.text();

  if (!response.ok) {
    throw new Error(
      `OpenStreetMap hospital lookup failed.${rawText ? ` ${rawText.slice(0, 160)}` : ""}`
    );
  }

  let payload;

  try {
    payload = JSON.parse(rawText);
  } catch (error) {
    throw new Error("OpenStreetMap returned an unexpected response.");
  }

  const hospitals = (Array.isArray(payload) ? payload : [])
    .map((place) => {
      const pointLatitude = Number(place.lat);
      const pointLongitude = Number(place.lon);

      if (!Number.isFinite(pointLatitude) || !Number.isFinite(pointLongitude)) {
        return null;
      }

      const distanceKm = calculateDistanceKm(
        { latitude, longitude },
        { latitude: pointLatitude, longitude: pointLongitude }
      );

      return {
        name: place.display_name?.split(",")[0] || place.name || "Nearby hospital",
        address: buildAddress(place.address),
        latitude: pointLatitude,
        longitude: pointLongitude,
        distanceKm
      };
    })
    .filter(Boolean)
    .sort((left, right) => left.distanceKm - right.distanceKm);

  const [hospital] = hospitals;

  if (!hospital) {
    throw new Error("No nearby hospital was found for this location.");
  }

  return {
    name: hospital.name,
    address: hospital.address,
    distanceKm: hospital.distanceKm,
    distanceLabel: formatDistance(hospital.distanceKm),
    directionsUrl: buildDirectionsUrl({
      fromLatitude: latitude,
      fromLongitude: longitude,
      toLatitude: hospital.latitude,
      toLongitude: hospital.longitude
    })
  };
};

module.exports = {
  findNearestHospital
};

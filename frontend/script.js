const form = document.getElementById("triage-form");
const symptomsInput = document.getElementById("symptoms");
const submitButton = document.getElementById("submit-button");
const resultCard = document.getElementById("result-card");
const riskBadge = document.getElementById("risk-badge");
const sourceBadge = document.getElementById("source-badge");
const sourceNote = document.getElementById("source-note");
const possibleCause = document.getElementById("possible-cause");
const recommendedAction = document.getElementById("recommended-action");
const disclaimer = document.getElementById("disclaimer");
const hospitalPanel = document.getElementById("hospital-panel");
const hospitalNote = document.getElementById("hospital-note");
const hospitalButton = document.getElementById("hospital-button");
const hospitalLink = document.getElementById("hospital-link");
const hospitalDetails = document.getElementById("hospital-details");
const hospitalName = document.getElementById("hospital-name");
const hospitalMeta = document.getElementById("hospital-meta");

const setRiskBadge = (riskLevel) => {
  riskBadge.textContent = riskLevel;
  riskBadge.className = "risk-badge";

  if (riskLevel === "Low") {
    riskBadge.classList.add("risk-low");
  } else if (riskLevel === "Moderate") {
    riskBadge.classList.add("risk-moderate");
  } else if (riskLevel === "High") {
    riskBadge.classList.add("risk-high");
  }
};

const setSourceBadge = (source = "") => {
  const normalizedSource = source.toLowerCase();
  sourceBadge.className = "source-badge";

  if (normalizedSource === "gemini") {
    sourceBadge.textContent = "Gemini API";
    sourceBadge.classList.add("source-gemini");
    sourceNote.textContent = "Primary AI response generated through Gemini.";
    return;
  }

  if (normalizedSource.includes("fallback")) {
    sourceBadge.textContent = "Safety Fallback";
    sourceBadge.classList.add("source-fallback");
    sourceNote.textContent =
      "A backup safety path was used because the Gemini response was unavailable or needed correction.";
    return;
  }

  sourceBadge.textContent = "Unknown Source";
  sourceNote.textContent = "The source of this analysis could not be determined.";
};

const setHospitalPanel = (riskLevel) => {
  hospitalDetails.hidden = true;
  hospitalLink.hidden = true;
  hospitalLink.removeAttribute("href");

  if (riskLevel === "High") {
    hospitalPanel.hidden = false;
    hospitalNote.textContent =
      "This result suggests urgent care may be needed. Use your location to load the nearest hospital and navigation link.";
    return;
  }

  if (riskLevel === "Moderate") {
    hospitalPanel.hidden = false;
    hospitalNote.textContent =
      "If you want in-person medical care, use your location to load the nearest hospital and navigation link.";
    return;
  }

  hospitalPanel.hidden = true;
};

const setLoadingState = (isLoading) => {
  submitButton.disabled = isLoading;
  submitButton.textContent = isLoading ? "Analyzing..." : "Analyze Symptoms";
};

const parseJsonResponse = async (response, fallbackMessage) => {
  const rawText = await response.text();

  try {
    return JSON.parse(rawText);
  } catch (error) {
    if (rawText.trim().startsWith("<!DOCTYPE") || rawText.trim().startsWith("<html")) {
      throw new Error(
        "The server returned HTML instead of API data. Restart the Node server and try again."
      );
    }

    throw new Error(fallbackMessage);
  }
};

hospitalButton.addEventListener("click", () => {
  if (!navigator.geolocation) {
    hospitalNote.textContent =
      "Location is not available in this browser, so the nearest hospital cannot be loaded automatically.";
    return;
  }

  hospitalButton.disabled = true;
  hospitalButton.textContent = "Locating...";

  navigator.geolocation.getCurrentPosition(
    async ({ coords }) => {
      hospitalNote.textContent = "Finding the nearest hospital...";

      try {
        const response = await fetch("/api/hospitals/nearest", {
          method: "POST",
          headers: {
            "Content-Type": "application/json"
          },
          body: JSON.stringify({
            latitude: coords.latitude,
            longitude: coords.longitude
          })
        });

        const payload = await parseJsonResponse(
          response,
          "Unable to read the nearest hospital response."
        );

        if (!response.ok) {
          throw new Error(payload.error || "Unable to load nearest hospital.");
        }

        hospitalName.textContent = payload.name;
        hospitalMeta.textContent = `${payload.distanceLabel} away${payload.address ? ` | ${payload.address}` : ""}`;
        hospitalDetails.hidden = false;

        if (payload.directionsUrl) {
          hospitalLink.href = payload.directionsUrl;
          hospitalLink.hidden = false;
        }

        hospitalNote.textContent =
          "Nearest hospital found based on your current location using OpenStreetMap data.";
      } catch (error) {
        hospitalDetails.hidden = true;
        hospitalLink.hidden = true;
        hospitalNote.textContent =
          error.message || "Unable to load the nearest hospital right now.";
      } finally {
        hospitalButton.disabled = false;
        hospitalButton.textContent = "Find Nearest Hospital";
      }
    },
    () => {
      hospitalNote.textContent =
        "Location access was unavailable, so the nearest hospital could not be loaded automatically.";
      hospitalButton.disabled = false;
      hospitalButton.textContent = "Find Nearest Hospital";
    },
    {
      enableHighAccuracy: true,
      timeout: 10000
    }
  );
});

form.addEventListener("submit", async (event) => {
  event.preventDefault();

  const symptoms = symptomsInput.value.trim();
  if (!symptoms) {
    return;
  }

  setLoadingState(true);

  try {
    const response = await fetch("/api/triage", {
      method: "POST",
      headers: {
        "Content-Type": "application/json"
      },
      body: JSON.stringify({ symptoms })
    });

    const payload = await parseJsonResponse(
      response,
      "Unable to read the triage response."
    );

    if (!response.ok) {
      throw new Error(payload.error || "Unable to analyze symptoms.");
    }

    setRiskBadge(payload.riskLevel);
    setSourceBadge(payload.source);
    setHospitalPanel(payload.riskLevel);
    possibleCause.textContent = payload.possibleCause;
    recommendedAction.textContent = payload.recommendedAction;
    disclaimer.textContent = payload.disclaimer;
    resultCard.hidden = false;
  } catch (error) {
    setRiskBadge("High");
    setSourceBadge("safety-fallback");
    setHospitalPanel("High");
    possibleCause.textContent =
      "The system could not fully process the request, so a cautious response is being shown.";
    recommendedAction.textContent =
      "If symptoms are severe, worsening, or feel urgent, seek immediate medical care. Otherwise, contact a healthcare professional.";
    disclaimer.textContent =
      "This is not a medical diagnosis. Please consult a professional.";
    resultCard.hidden = false;
    console.error(error);
  } finally {
    setLoadingState(false);
  }
});

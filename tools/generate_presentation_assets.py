from pathlib import Path
from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parents[1]
ARTIFACTS = ROOT / "artifacts"
ARTIFACTS.mkdir(exist_ok=True)


def get_font(size, bold=False):
    candidates = [
        "C:/Windows/Fonts/arialbd.ttf" if bold else "C:/Windows/Fonts/arial.ttf",
        "C:/Windows/Fonts/calibrib.ttf" if bold else "C:/Windows/Fonts/calibri.ttf"
    ]
    for candidate in candidates:
        if Path(candidate).exists():
            return ImageFont.truetype(candidate, size=size)
    return ImageFont.load_default()


TITLE = get_font(42, bold=True)
SUBTITLE = get_font(24, bold=True)
BODY = get_font(20)
SMALL = get_font(17)


PALETTE = {
    "bg": "#f6efe6",
    "panel": "#ffffff",
    "ink": "#19323c",
    "muted": "#5b6f78",
    "teal": "#0f766e",
    "teal_light": "#d9f0ec",
    "blue": "#155eef",
    "sand": "#fdfaf5",
    "red": "#b42318",
    "amber": "#b7791f",
    "green": "#1f7a53",
    "line": "#d7e0e4",
}


def rounded_panel(draw, xy, fill, outline=None, radius=28, width=2):
    draw.rounded_rectangle(xy, radius=radius, fill=fill, outline=outline, width=width)


def arrow(draw, start, end, color, width=6):
    draw.line([start, end], fill=color, width=width)
    ex, ey = end
    sx, sy = start
    dx = ex - sx
    dy = ey - sy
    if abs(dx) > abs(dy):
        sign = 1 if dx >= 0 else -1
        draw.polygon(
            [(ex, ey), (ex - 18 * sign, ey - 10), (ex - 18 * sign, ey + 10)],
            fill=color
        )
    else:
        sign = 1 if dy >= 0 else -1
        draw.polygon(
            [(ex, ey), (ex - 10, ey - 18 * sign), (ex + 10, ey - 18 * sign)],
            fill=color
        )


def centered_text(draw, box, text, font, fill):
    left, top, right, bottom = box
    bbox = draw.multiline_textbbox((0, 0), text, font=font, spacing=6, align="center")
    width = bbox[2] - bbox[0]
    height = bbox[3] - bbox[1]
    x = left + (right - left - width) / 2
    y = top + (bottom - top - height) / 2
    draw.multiline_text((x, y), text, font=font, fill=fill, spacing=6, align="center")


def create_process_diagram():
    image = Image.new("RGB", (1600, 900), PALETTE["sand"])
    draw = ImageDraw.Draw(image)
    draw.text((70, 45), "CareSignal triage flow", font=TITLE, fill=PALETTE["ink"])
    draw.text(
        (70, 105),
        "From symptom input to safe action and hospital guidance",
        font=BODY,
        fill=PALETTE["muted"],
    )

    steps = [
        ("1. User enters\nsymptoms", PALETTE["teal_light"]),
        ("2. Gemini prompt\nwith triage rules", "#e8efff"),
        ("3. Parser converts\ntext to fields", "#fff4df"),
        ("4. Validator checks\nsafety and structure", "#ffe6e1"),
        ("5. Risk result +\nrecommended action", "#e9f7ef"),
        ("6. If needed, load\nnearest hospital", "#f2eefc"),
    ]

    x = 70
    y = 250
    w = 220
    h = 150
    gap = 28
    for index, (label, color) in enumerate(steps):
        rounded_panel(draw, (x, y, x + w, y + h), fill=color, outline=PALETTE["line"])
        centered_text(draw, (x + 18, y + 18, x + w - 18, y + h - 18), label, SUBTITLE, PALETTE["ink"])
        if index < len(steps) - 1:
            arrow(draw, (x + w, y + h / 2), (x + w + gap - 6, y + h / 2), PALETTE["teal"])
        x += w + gap

    rounded_panel(draw, (210, 500, 735, 760), fill="#ffffff", outline=PALETTE["line"])
    draw.text((240, 535), "Safety guardrails", font=SUBTITLE, fill=PALETTE["ink"])
    bullets = [
        "Emergency symptoms force High risk",
        "Diagnosis-style wording is sanitized",
        "Fallback logic keeps the prototype reliable",
        "Every response includes a medical disclaimer",
    ]
    y = 585
    for bullet in bullets:
        draw.ellipse((245, y + 8, 259, y + 22), fill=PALETTE["teal"])
        draw.text((275, y), bullet, font=BODY, fill=PALETTE["ink"])
        y += 42

    rounded_panel(draw, (855, 500, 1450, 760), fill="#ffffff", outline=PALETTE["line"])
    draw.text((885, 535), "Why this matters", font=SUBTITLE, fill=PALETTE["ink"])
    notes = [
        "Reduces panic from symptom uncertainty",
        "Encourages timely care for urgent cases",
        "Works even when Gemini is unavailable",
        "Connects people to nearby hospitals fast",
    ]
    y = 585
    for note in notes:
        draw.rectangle((892, y + 9, 906, y + 23), fill=PALETTE["blue"])
        draw.text((925, y), note, font=BODY, fill=PALETTE["ink"])
        y += 42

    image.save(ARTIFACTS / "process-flow.png")


def create_architecture_diagram():
    image = Image.new("RGB", (1600, 900), "#f7fbfd")
    draw = ImageDraw.Draw(image)
    draw.text((70, 45), "CareSignal architecture", font=TITLE, fill=PALETTE["ink"])
    draw.text((70, 105), "Simple web stack designed for safe AI triage and scalable deployment", font=BODY, fill=PALETTE["muted"])

    tiers = [
        ((110, 250, 420, 650), "Frontend\nHTML + CSS + JS", [
            "Symptom input form",
            "Risk and action display",
            "Hospital lookup trigger",
            "Responsive single-page UI",
        ], PALETTE["teal_light"]),
        ((520, 210, 1070, 690), "Backend\nExpress API", [
            "/api/triage route",
            "Gemini service",
            "Parser + validator",
            "Heuristic fallback",
            "/api/hospitals route",
        ], "#ffffff"),
        ((1170, 250, 1490, 650), "External services", [
            "Gemini 2.5 Flash",
            "OpenStreetMap Overpass",
            "Directions URL output",
        ], "#eef3ff"),
    ]

    for box, title, lines, color in tiers:
        rounded_panel(draw, box, fill=color, outline=PALETTE["line"])
        draw.text((box[0] + 28, box[1] + 28), title, font=SUBTITLE, fill=PALETTE["ink"])
        y = box[1] + 110
        for line in lines:
            draw.ellipse((box[0] + 32, y + 8, box[0] + 46, y + 22), fill=PALETTE["teal"])
            draw.text((box[0] + 62, y), line, font=BODY, fill=PALETTE["ink"])
            y += 46

    arrow(draw, (420, 450), (510, 450), PALETTE["teal"])
    arrow(draw, (1070, 450), (1160, 450), PALETTE["blue"])

    rounded_panel(draw, (520, 735, 1070, 840), fill="#fff7e8", outline="#f0d39a")
    centered_text(
        draw,
        (550, 754, 1040, 820),
        "Deployment-ready path: static frontend + Node API on Google Cloud Run or similar managed hosting",
        SMALL,
        PALETTE["ink"],
    )

    image.save(ARTIFACTS / "architecture-diagram.png")


def create_wireframes():
    image = Image.new("RGB", (1600, 900), "#fffdf9")
    draw = ImageDraw.Draw(image)
    draw.text((70, 45), "Proposed user experience", font=TITLE, fill=PALETTE["ink"])
    draw.text((70, 105), "Two key MVP states designed for speed, clarity, and trust", font=BODY, fill=PALETTE["muted"])

    cards = [
        (140, "Input screen", "Describe symptoms\nAnalyze Symptoms\n\nExplain that the tool is triage only,\nnot diagnosis."),
        (840, "Triage result", "Risk badge\nPossible cause\nRecommended action\nNearby hospital CTA"),
    ]
    for x, header, body in cards:
        rounded_panel(draw, (x, 190, x + 520, 770), fill="#ffffff", outline=PALETTE["line"])
        rounded_panel(draw, (x + 45, 245, x + 475, 720), fill=PALETTE["sand"], outline="#e3e8eb", radius=22)
        draw.rectangle((x + 80, 290, x + 440, 330), fill="#d7ece9")
        draw.text((x + 85, 198), header, font=SUBTITLE, fill=PALETTE["ink"])
        y = 365
        for line in body.split("\n"):
            draw.rounded_rectangle((x + 80, y, x + 440, y + 42), radius=18, fill="#ffffff", outline="#dde5e8")
            draw.text((x + 98, y + 10), line, font=SMALL, fill=PALETTE["ink"])
            y += 58
        draw.rounded_rectangle((x + 80, 645, x + 300, 690), radius=22, fill=PALETTE["teal"])
        draw.text((x + 122, 656), "Primary Action", font=SMALL, fill="#ffffff")

    image.save(ARTIFACTS / "wireframes.png")


def create_result_state_html():
    html = f"""<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>CareSignal Result Snapshot</title>
    <link rel="stylesheet" href="file:///{(ROOT / 'frontend' / 'styles.css').as_posix()}" />
    <style>
      #result-card {{ display: block !important; }}
      #hospital-panel, #hospital-details, #hospital-link {{ display: block !important; }}
      #hospital-link {{ width: fit-content; }}
      body {{ padding: 20px; }}
    </style>
  </head>
  <body>
    <main class="page-shell">
      <section class="result-card" id="result-card">
        <div class="result-header">
          <div class="result-heading">
            <p class="eyebrow">Triage Result</p>
            <p id="source-note" class="source-note">Primary AI response generated through Gemini, with guardrails ready if the AI output is unavailable or unsafe.</p>
          </div>
          <div class="result-status">
            <span id="source-badge" class="source-badge source-gemini">Gemini API</span>
            <span id="risk-badge" class="risk-badge risk-high">High</span>
          </div>
        </div>

        <div class="result-grid">
          <article>
            <h2>Possible Cause</h2>
            <p id="possible-cause">These symptoms may indicate a serious cardiac or respiratory issue that needs urgent medical assessment.</p>
          </article>
          <article>
            <h2>Recommended Action</h2>
            <p id="recommended-action">Seek emergency care immediately or call local emergency services now. If possible, travel to the nearest hospital with support from another person.</p>
          </article>
        </div>

        <section id="hospital-panel" class="hospital-panel">
          <div>
            <p class="eyebrow">Nearby Care</p>
            <h2>Need help getting to a hospital?</h2>
            <p id="hospital-note" class="hospital-note">The app can use location access to load the nearest hospital and an OpenStreetMap navigation link.</p>
            <div id="hospital-details" class="hospital-details">
              <p class="hospital-name" id="hospital-name">Nearby hospital</p>
              <p class="hospital-meta" id="hospital-meta">1.8 km away | Address loaded from OpenStreetMap data</p>
            </div>
          </div>
          <div class="hospital-actions">
            <button type="button" class="secondary-button">Find Nearest Hospital</button>
            <a class="ghost-button hospital-link" href="#">Navigate in OpenStreetMap</a>
          </div>
        </section>

        <p id="disclaimer" class="disclaimer">This is not a medical diagnosis. Please consult a professional.</p>
      </section>
    </main>
  </body>
</html>
"""
    (ARTIFACTS / "result-state.html").write_text(html, encoding="utf-8")


def main():
    create_process_diagram()
    create_architecture_diagram()
    create_wireframes()
    create_result_state_html()


if __name__ == "__main__":
    main()

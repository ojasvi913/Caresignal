$ErrorActionPreference = "Stop"

function Get-RgbColor([int]$r, [int]$g, [int]$b) {
  return $r + (256 * $g) + (65536 * $b)
}

function Remove-TextShapes($slide) {
  for ($i = $slide.Shapes.Count; $i -ge 1; $i--) {
    $shape = $slide.Shapes.Item($i)
    if ($shape.HasTextFrame -and $shape.TextFrame.HasText) {
      $shape.Delete()
    }
  }
}

function Add-TextBox($slide, [string]$text, [float]$left, [float]$top, [float]$width, [float]$height, [int]$fontSize = 20, [int]$color = 0, [bool]$bold = $false, [string]$fontName = "Aptos", [int]$align = 1) {
  $shape = $slide.Shapes.AddTextbox(1, $left, $top, $width, $height)
  $shape.TextFrame.TextRange.Text = $text
  $shape.TextFrame2.MarginLeft = 6
  $shape.TextFrame2.MarginRight = 6
  $shape.TextFrame2.MarginTop = 4
  $shape.TextFrame2.MarginBottom = 4
  $shape.Line.Visible = 0
  $shape.Fill.Visible = 0

  $range = $shape.TextFrame.TextRange
  $range.Font.Name = $fontName
  $range.Font.Size = $fontSize
  $range.Font.Bold = [int]$bold
  $range.Font.Color.RGB = $color
  $range.ParagraphFormat.Alignment = $align
  return $shape
}

function Add-Card($slide, [float]$left, [float]$top, [float]$width, [float]$height, [int]$fillColor, [int]$lineColor) {
  $shape = $slide.Shapes.AddShape(1, $left, $top, $width, $height)
  $shape.Fill.ForeColor.RGB = $fillColor
  $shape.Line.ForeColor.RGB = $lineColor
  $shape.Line.Weight = 1.2
  return $shape
}

function Add-Title($slide, [string]$text) {
  $titleColor = Get-RgbColor 22 43 54
  Add-TextBox $slide $text 22 16 676 34 22 $titleColor $true "Aptos Display" 1 | Out-Null
}

function Add-Badge($slide, [string]$text, [float]$left, [float]$top, [float]$width, [int]$fillColor, [int]$textColor) {
  $shape = $slide.Shapes.AddShape(5, $left, $top, $width, 24)
  $shape.Fill.ForeColor.RGB = $fillColor
  $shape.Line.Visible = 0
  $shape.TextFrame.TextRange.Text = $text
  $shape.TextFrame.TextRange.Font.Name = "Aptos"
  $shape.TextFrame.TextRange.Font.Size = 10
  $shape.TextFrame.TextRange.Font.Bold = -1
  $shape.TextFrame.TextRange.Font.Color.RGB = $textColor
  $shape.TextFrame.TextRange.ParagraphFormat.Alignment = 2
  return $shape
}

$root = "C:\Users\admin\Desktop\GSCproject"
$deckPath = Join-Path $root "artifacts\CareSignal_Hackathon_Deck.pptx"
$processImage = Join-Path $root "artifacts\process-flow.png"
$wireframesImage = Join-Path $root "artifacts\wireframes.png"
$architectureImage = Join-Path $root "artifacts\architecture-diagram.png"
$landingImage = Join-Path $root "artifacts\landing.png"
$resultImage = Join-Path $root "artifacts\result.png"

$ink = Get-RgbColor 25 50 60
$muted = Get-RgbColor 91 111 120
$teal = Get-RgbColor 15 118 110
$tealLight = Get-RgbColor 225 244 240
$blue = Get-RgbColor 21 94 239
$green = Get-RgbColor 31 122 83
$amber = Get-RgbColor 183 121 31
$red = Get-RgbColor 180 35 24
$sand = Get-RgbColor 253 250 245
$line = Get-RgbColor 218 228 232
$lavender = Get-RgbColor 241 236 252
$pink = Get-RgbColor 255 235 233

$ppt = New-Object -ComObject PowerPoint.Application
$ppt.Visible = -1
$presentation = $ppt.Presentations.Open($deckPath, $false, $false, $false)

try {
  foreach ($slide in $presentation.Slides) {
    Remove-TextShapes $slide
  }

  $slide = $presentation.Slides.Item(1)
  Add-Badge $slide "Google Solution Challenge 2026" 28 72 172 $teal $sand | Out-Null
  Add-TextBox $slide "CareSignal" 28 108 400 58 28 $ink $true "Aptos Display" 1 | Out-Null
  Add-TextBox $slide "AI-powered healthcare triage that turns symptom uncertainty into safe next steps." 28 158 470 66 18 $ink $false "Aptos" 1 | Out-Null
  Add-TextBox $slide "Gemini-driven triage with safety validation, emergency escalation, and nearby hospital guidance." 28 230 480 44 13 $muted $false "Aptos" 1 | Out-Null
  Add-Badge $slide "Built with Gemini 2.5 Flash" 28 294 150 $blue $sand | Out-Null
  Add-Badge $slide "Hackathon-ready MVP" 188 294 118 $green $sand | Out-Null
  Add-Card $slide 465 105 215 175 $sand $line | Out-Null
  Add-TextBox $slide "Problem" 485 123 80 20 12 $teal $true "Aptos" 1 | Out-Null
  Add-TextBox $slide "People often delay care or panic unnecessarily because they cannot judge symptom urgency fast enough." 485 145 180 78 14 $ink $false "Aptos" 1 | Out-Null
  Add-TextBox $slide "CareSignal classifies urgency, explains the situation in safe language, and points users to the nearest hospital when needed." 485 224 180 52 12 $muted $false "Aptos" 1 | Out-Null

  $slide = $presentation.Slides.Item(2)
  Add-Title $slide "Team Details"
  Add-Card $slide 32 78 655 275 $sand $line | Out-Null
  Add-Badge $slide "Prototype theme: Responsible AI for health access" 44 92 238 $teal $sand | Out-Null
  Add-TextBox $slide "Team name" 48 132 120 20 12 $teal $true "Aptos" 1 | Out-Null
  Add-TextBox $slide "CareSignal" 48 152 250 24 22 $ink $true "Aptos Display" 1 | Out-Null
  Add-TextBox $slide "Team leader" 350 132 120 20 12 $teal $true "Aptos" 1 | Out-Null
  Add-TextBox $slide "Ojasvi" 350 152 250 24 22 $ink $true "Aptos Display" 1 | Out-Null
  Add-TextBox $slide "Problem statement" 48 210 180 22 12 $teal $true "Aptos" 1 | Out-Null
  Add-TextBox $slide "Millions of people struggle to decide whether symptoms are minor, urgent, or emergency-level. Delayed action can become dangerous, while overreaction can overwhelm already stretched healthcare systems. CareSignal helps users understand urgency quickly without pretending to diagnose them." 48 236 585 95 15 $ink $false "Aptos" 1 | Out-Null

  $slide = $presentation.Slides.Item(3)
  Add-Title $slide "Brief About The Solution"
  Add-Card $slide 30 78 300 250 $sand $line | Out-Null
  Add-Badge $slide "What the product does" 42 92 132 $teal $sand | Out-Null
  Add-TextBox $slide "Users enter symptoms in plain language and receive:`r`n`r`n- A clear risk level`r`n- A broad possible cause`r`n- A recommended next step`r`n- A medical disclaimer every time" 42 125 265 170 16 $ink $false "Aptos" 1 | Out-Null
  Add-Card $slide 360 78 330 250 $tealLight $line | Out-Null
  Add-Badge $slide "Why it is reliable" 372 92 112 $blue $sand | Out-Null
  Add-TextBox $slide "CareSignal does not trust model output blindly.`r`n`r`nGemini responses are parsed, validated, corrected for unsafe wording, and replaced by a heuristic fallback whenever the AI call fails or violates triage rules." 372 125 290 170 16 $ink $false "Aptos" 1 | Out-Null

  $slide = $presentation.Slides.Item(4)
  Add-Title $slide "Opportunities"
  Add-Card $slide 26 82 205 255 $sand $line | Out-Null
  Add-Badge $slide "Differentiation" 42 96 98 $teal $sand | Out-Null
  Add-TextBox $slide "Unlike generic symptom checkers, CareSignal is built around triage, not diagnosis. Its language is intentionally cautious, the outputs are structured, and emergency cases are automatically escalated." 40 128 178 145 15 $ink $false "Aptos" 1 | Out-Null
  Add-Card $slide 257 82 205 255 $sand $line | Out-Null
  Add-Badge $slide "Problem solving" 272 96 92 $blue $sand | Out-Null
  Add-TextBox $slide "The product reduces hesitation by giving people a fast first response. It also cuts friction between concern and action by helping users find a nearby hospital when risk is moderate or high." 271 128 178 145 15 $ink $false "Aptos" 1 | Out-Null
  Add-Card $slide 488 82 205 255 $sand $line | Out-Null
  Add-Badge $slide "USP" 503 96 40 $green $sand | Out-Null
  Add-TextBox $slide "AI triage + safety validation + fallback reliability + hospital routing in one simple MVP. This makes the prototype practical for demos and realistic for future deployment." 502 128 178 145 15 $ink $false "Aptos" 1 | Out-Null

  $slide = $presentation.Slides.Item(5)
  Add-Title $slide "Features Offered By The Solution"
  $featureCards = @(
    @{L=28;T=92;W=204;H=95;Title="Plain-language symptom input";Body="Users describe symptoms naturally instead of selecting rigid checkboxes.";Fill=$sand},
    @{L=258;T=92;W=204;H=95;Title="Structured triage output";Body="Every result returns risk level, possible cause, action, and disclaimer.";Fill=$tealLight},
    @{L=488;T=92;W=204;H=95;Title="Emergency escalation";Body="Critical symptom patterns are automatically forced to High risk.";Fill=$pink},
    @{L=28;T=210;W=204;H=95;Title="Gemini + fallback";Body="The app still works if Gemini is unavailable, slow, or unsafe.";Fill=$lavender},
    @{L=258;T=210;W=204;H=95;Title="Nearby hospital finder";Body="Location-based lookup provides hospital details and navigation links.";Fill=$sand},
    @{L=488;T=210;W=204;H=95;Title="Responsive MVP";Body="A lightweight web interface keeps the product accessible across devices.";Fill=$tealLight}
  )
  foreach ($item in $featureCards) {
    Add-Card $slide $item.L $item.T $item.W $item.H $item.Fill $line | Out-Null
    Add-TextBox $slide $item.Title ($item.L + 12) ($item.T + 10) ($item.W - 24) 24 13 $teal $true "Aptos" 1 | Out-Null
    Add-TextBox $slide $item.Body ($item.L + 12) ($item.T + 38) ($item.W - 24) 48 12 $ink $false "Aptos" 1 | Out-Null
  }

  $slide = $presentation.Slides.Item(6)
  Add-Title $slide "Process Flow Diagram"
  $slide.Shapes.AddPicture($processImage, $false, $true, 38, 82, 645, 298) | Out-Null

  $slide = $presentation.Slides.Item(7)
  Add-Title $slide "Wireframes And UX Direction"
  $slide.Shapes.AddPicture($wireframesImage, $false, $true, 36, 80, 648, 298) | Out-Null

  $slide = $presentation.Slides.Item(8)
  Add-Title $slide "Architecture Diagram"
  $slide.Shapes.AddPicture($architectureImage, $false, $true, 36, 80, 648, 298) | Out-Null

  $slide = $presentation.Slides.Item(9)
  Add-Title $slide "Technologies Used"
  Add-Card $slide 28 88 205 228 $sand $line | Out-Null
  Add-TextBox $slide "Frontend" 42 102 90 18 14 $teal $true "Aptos" 1 | Out-Null
  Add-TextBox $slide "HTML5`r`nCSS3`r`nVanilla JavaScript`r`nResponsive layout" 42 128 160 110 16 $ink $false "Aptos" 1 | Out-Null
  Add-Card $slide 258 88 205 228 $tealLight $line | Out-Null
  Add-TextBox $slide "Backend" 272 102 90 18 14 $blue $true "Aptos" 1 | Out-Null
  Add-TextBox $slide "Node.js`r`nExpress.js`r`nREST API routes`r`nValidation utilities" 272 128 160 110 16 $ink $false "Aptos" 1 | Out-Null
  Add-Card $slide 488 88 205 228 $sand $line | Out-Null
  Add-TextBox $slide "AI + Services" 502 102 100 18 14 $green $true "Aptos" 1 | Out-Null
  Add-TextBox $slide "Gemini 2.5 Flash`r`nOpenStreetMap Overpass API`r`nOpenStreetMap directions links`r`ndotenv configuration" 502 128 160 110 16 $ink $false "Aptos" 1 | Out-Null
  Add-Badge $slide "Why this stack works: lightweight, explainable, low-cost, and easy to deploy on managed cloud infrastructure." 64 338 590 $teal $sand | Out-Null

  $slide = $presentation.Slides.Item(10)
  Add-Title $slide "Estimated Implementation Cost"
  Add-Badge $slide "Projected pilot estimate" 34 86 128 $teal $sand | Out-Null
  Add-Card $slide 28 118 664 208 $sand $line | Out-Null
  Add-TextBox $slide "Infrastructure cost outlook" 46 138 240 20 15 $ink $true "Aptos" 1 | Out-Null
  Add-TextBox $slide "- Frontend hosting can stay on a free or low-cost static plan.`r`n- Backend API can run on Google Cloud Run or similar managed hosting.`r`n- Gemini usage remains low for a prototype and scales with traffic.`r`n- OpenStreetMap hospital lookup does not require a paid maps SDK.`r`n- Overall student pilot estimate: low-cost to operate, with pay-as-you-scale flexibility." 46 170 610 125 16 $ink $false "Aptos" 1 | Out-Null

  $slide = $presentation.Slides.Item(11)
  Add-Title $slide "Snapshots Of The MVP"
  Add-Badge $slide "Actual local prototype capture" 44 82 156 $teal $sand | Out-Null
  $slide.Shapes.AddPicture($landingImage, $false, $true, 34, 114, 300, 180) | Out-Null
  $slide.Shapes.AddPicture($resultImage, $false, $true, 388, 114, 300, 180) | Out-Null
  Add-TextBox $slide "Landing and symptom entry screen" 54 298 240 18 11 $muted $false "Aptos" 1 | Out-Null
  Add-TextBox $slide "Triage result with urgent-care routing" 420 298 230 18 11 $muted $false "Aptos" 1 | Out-Null

  $slide = $presentation.Slides.Item(12)
  Add-Title $slide "Additional Details And Future Development"
  Add-Card $slide 30 86 312 240 $sand $line | Out-Null
  Add-Badge $slide "Next product steps" 44 100 112 $teal $sand | Out-Null
  Add-TextBox $slide "- Cloud deployment for public access`r`n- Multilingual triage support`r`n- Voice input for accessibility`r`n- Doctor or telemedicine escalation`r`n- Better location-aware care recommendations" 46 134 270 160 16 $ink $false "Aptos" 1 | Out-Null
  Add-Card $slide 370 86 322 240 $tealLight $line | Out-Null
  Add-Badge $slide "Long-term impact" 384 100 104 $blue $sand | Out-Null
  Add-TextBox $slide "CareSignal can evolve into a trusted first-response layer for communities with limited health literacy, delayed access to care, or overloaded clinics. Its emphasis on safe AI behavior makes it suitable for responsible scaling." 386 134 280 160 16 $ink $false "Aptos" 1 | Out-Null

  $slide = $presentation.Slides.Item(13)
  Add-Title $slide "Submission Links"
  Add-Card $slide 32 88 656 246 $sand $line | Out-Null
  Add-Badge $slide "Only verified links are filled. Missing submission items are marked clearly." 44 102 330 $teal $sand | Out-Null
  Add-TextBox $slide "GitHub Public Repository" 52 138 200 18 14 $teal $true "Aptos" 1 | Out-Null
  Add-TextBox $slide "https://github.com/ojasvi913/Caresignal" 52 158 540 18 14 $blue $false "Aptos" 1 | Out-Null
  Add-TextBox $slide "Demo Video Link (3 Minutes)" 52 196 210 18 14 $teal $true "Aptos" 1 | Out-Null
  Add-TextBox $slide "To be added before final submission" 52 216 280 18 14 $red $false "Aptos" 1 | Out-Null
  Add-TextBox $slide "MVP Link" 52 254 80 18 14 $teal $true "Aptos" 1 | Out-Null
  Add-TextBox $slide "Cloud deployment URL to be added before submission" 52 274 360 18 14 $red $false "Aptos" 1 | Out-Null
  Add-TextBox $slide "Working Prototype Link" 52 312 160 18 14 $teal $true "Aptos" 1 | Out-Null
  Add-TextBox $slide "Current working prototype runs locally from this repository" 52 332 380 18 14 $ink $false "Aptos" 1 | Out-Null

  $slide = $presentation.Slides.Item(14)
  Add-Title $slide "Why This Project Can Win"
  Add-Card $slide 32 84 656 250 $tealLight $line | Out-Null
  Add-Badge $slide "Hackathon positioning" 46 98 118 $green $sand | Out-Null
  Add-TextBox $slide "CareSignal stands out because it pairs a strong social problem with practical execution. It is not just an idea deck: the repo already contains a working symptom triage MVP, automated tests, nearby-hospital routing, Gemini integration, and safety fallback behavior for demo reliability." 52 132 605 90 18 $ink $false "Aptos" 1 | Out-Null
  Add-TextBox $slide "It aligns well with SDG 3 by improving access to timely health guidance, while also demonstrating responsible AI design instead of unchecked medical automation." 52 232 605 58 18 $ink $false "Aptos" 1 | Out-Null

  $slide = $presentation.Slides.Item(15)
  Add-TextBox $slide "Thank You" 225 120 270 50 30 $sand $true "Aptos Display" 2 | Out-Null
  Add-TextBox $slide "CareSignal" 245 178 230 28 18 $sand $true "Aptos" 2 | Out-Null
  Add-TextBox $slide "AI healthcare triage with safe next-step guidance" 175 214 370 26 14 $sand $false "Aptos" 2 | Out-Null

  $presentation.Save()
}
finally {
  $presentation.Close()
  $ppt.Quit()
  [System.Runtime.Interopservices.Marshal]::ReleaseComObject($presentation) | Out-Null
  [System.Runtime.Interopservices.Marshal]::ReleaseComObject($ppt) | Out-Null
  [gc]::Collect()
  [gc]::WaitForPendingFinalizers()
}

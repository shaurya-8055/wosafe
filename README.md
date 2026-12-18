<h1 align="center">🛡️ wosafe</h1>

<p align="center">
  <img src="https://img.shields.io/badge/Android-Flutter-3ddc84?style=for-the-badge&logo=android&logoColor=white" alt="Android, built with Flutter">
  <img src="https://img.shields.io/badge/AI-on%20device-bf5af2?style=for-the-badge" alt="On-device AI">
  <img src="https://img.shields.io/badge/server-none-ff3b30?style=for-the-badge" alt="No server">
</p>
<p align="center">
  <a href="https://github.com/shaurya-8055/wosafe/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/shaurya-8055/wosafe/ci.yml?branch=main&style=flat-square&label=CI" alt="CI status"></a>
  <img src="https://img.shields.io/badge/Dart-3.9-0175c2?style=flat-square&logo=dart&logoColor=white" alt="Dart 3.9">
  <img src="https://img.shields.io/badge/telemetry-none-ff9f0a?style=flat-square" alt="No telemetry">
</p>

<h3 align="center">One tap, a shake or a scream texts your location to the people you trust.</h3>
<p align="center">A women's safety app for Android. The alerts work offline: SMS, GPS and AI that runs on the phone.</p>

Press **SOS** and wosafe texts your trusted contacts a Google Maps link to where you are. While the app is open, it can also send the alert for you: when you shake the phone hard, when its on-device AI hears a scream, shouting or glass breaking, or when you say **"bachao"** or **"help"** in Hindi. Every automatic alert shows a 10-second countdown first, so a false alarm costs one tap, not a text to everyone.

> [!IMPORTANT]
> wosafe is a student project, not an emergency service, and it isn't on the Play Store. If you are in danger, call **112**.

---

## 📑 Contents
[✨ Features](#-features) · [🚨 How SOS works](#-how-sos-works) · [🧠 On-device AI](#-on-device-ai) · [🔒 Privacy](#-privacy-what-leaves-your-phone) · [🔑 Permissions](#-permissions-and-why) · [⚠️ Limitations](#%EF%B8%8F-limitations-read-this) · [🛠️ Build](#%EF%B8%8F-build-from-source) · [🧪 Tests](#-tests) · [🗂️ Project layout](#%EF%B8%8F-project-layout) · [🗺️ Roadmap](#%EF%B8%8F-roadmap)

## ✨ Features

<table>
<tr>
<td width="33%" valign="top">

### 🚨 One-tap SOS
Texts every saved contact *"Help Me! SOS"* plus a Google Maps link to your location. Tap again (and enter your PIN, if you've set one) to stop: your contacts get *"I am safe now"*.
</td>
<td width="33%" valign="top">

### 📳 Shake to alert
Three hard shakes (over 3 g within 3 seconds) start the SOS countdown. You can turn it off in Settings.
</td>
<td width="33%" valign="top">

### 🔊 Hears danger
On-device AI listens for screams, shouting, crying, gunshots, glass breaking and car alarms, and for the Hindi words *बचाओ* and *हेल्प*.
</td>
</tr>
<tr>
<td valign="top">

### 🚕 Cab number plate
Point the camera at a cab's plate. wosafe reads it offline, fixes common OCR mix-ups (`0`↔`O`, `8`↔`B`), and texts the plate and your location to your contacts before you get in.
</td>
<td valign="top">

### 📷 Spy camera check
Turns the exposure down so camera lenses reflecting the torch and glowing infrared LEDs stand out, scans your Wi-Fi network for devices streaming video (RTSP ports 554 and 8554), and has an extra magnetometer reading to hold near a suspicious object.
</td>
<td valign="top">

### 🏠 Safe Home
While you head home, texts your location to one chosen contact every 15 minutes, until you turn it off.
</td>
</tr>
<tr>
<td valign="top">

### 📞 Fake call
A realistic incoming call rings after 5 seconds, so you have a reason to leave.
</td>
<td valign="top">

### ☎️ Helplines in one tap
Emergency 112, Women in distress 1091, Mahila helpline 181, Cyber crime 1930, Ambulance 102, Fire 101, and a swipe to report to NCW. Plus a loud siren.
</td>
<td valign="top">

### 📍 Nearby help
Police stations, hospitals, pharmacies and bus stops near you, opened in Google Maps. Quick links to Uber, Ola and Rapido.
</td>
</tr>
<tr>
<td valign="top">

### 📚 Safety articles
24 short articles in 6 topics: travel safety, online safety, your rights, work and campus, self-care, and using wosafe. Stored in the app, readable offline.
</td>
<td valign="top">

### 🥋 Self defence
Short videos of moves that work (needs internet).
</td>
<td valign="top">

### 👥 Trusted contacts
Pick contacts from your phonebook. Indian numbers are normalised to `+91…` so the SMS always goes through.
</td>
</tr>
</table>

## 🚨 How SOS works

1. **Trigger:** the SOS button (sends at once), or a shake, danger sound or keyword (shows a **10-second countdown** with *Cancel* and *Send now*).
2. **Location:** asks GPS for a fix for up to 10 seconds. If GPS is off or slow, it uses the last known position, so the alert still goes out.
3. **Text:** sends the message and a `maps.google.com` link to **every saved contact** as an ordinary SMS from your SIM. No internet is needed.
4. **Report:** tells you exactly how many texts went out (*"Sent 2 of 3. Check signal or SMS balance."*).
5. **Stop:** tap the button again and enter your 4-digit PIN (if you've set one in Settings). Contacts get *"I am safe now"* with your location.

Automatic alerts have a **60-second cooldown**, so one scream sends one alert, not twenty. If no contacts are saved, SOS offers to **call 112** instead.

## 🧠 On-device AI

Everything runs on the phone. No audio or image ever leaves it.

<details>
<summary><b>Danger sounds: YAMNet</b></summary>

- Google's **YAMNet** classifier (TensorFlow Lite, 3.9 MB, 521 AudioSet sound classes) runs in a **background isolate**, so the UI stays smooth.
- The microphone stream is resampled to 16 kHz. The app scores a 0.975-second window every half second.
- YAMNet often files a shouted word under *Speech*, with *Shout* and *Scream* as weak runners-up. So wosafe **adds up the vocal-distress classes** (shout, yell, scream, crying, wailing) and compares the sum to its own threshold (0.15). Other sounds (gunshot, glass, crash, car alarm) use 0.2.
- A live level bar shows what the AI is hearing, so you can see that it works.
</details>

<details>
<summary><b>Hindi keywords: Vosk</b></summary>

- The offline **Vosk** Hindi model (`vosk-model-small-hi-0.22`) gets the same 16 kHz samples, so one microphone stream feeds both models.
- A **restricted grammar** (`बचाओ`, `बचाओं`, `हेल्प`, everything else `[unk]`) means it only listens for the alert words, which keeps false alarms down.
- The first run unzips the ~43 MB model in the background. Sound detection works meanwhile.
</details>

<details>
<summary><b>Number plates: ML Kit OCR</b></summary>

- **Google ML Kit text recognition** reads the camera frame offline.
- A pure-Dart parser finds Indian registration numbers in the text: normal plates (`MH 12 DE 1433`, `DL 3C AB 1234`), the **BH series** (`22 BH 1234 AA`), and two-row plates.
- Letters and digits that OCR confuses are fixed by position (a letter where a digit must be, and the other way round), up to 3 fixes, so random text doesn't turn into a plate.
</details>

## 🔒 Privacy: what leaves your phone

- 📵 **There is no wosafe server.** No account, no sign-up, no analytics, no telemetry.
- 💬 The only things sent are the **SMS you trigger**: to your own contacts, from your own SIM.
- 🎙️ Audio is analysed in memory and thrown away. It's never recorded, saved or uploaded.
- 📇 Contacts, PIN and settings stay on the phone (in app storage).
- 🌐 The internet is used only to play self-defence videos (YouTube), to open Google Maps or cab apps when you tap them, and once to download the app's font (Figtree) from Google Fonts on first launch.

## 🔑 Permissions and why

| Permission | Used for |
|---|---|
| Send SMS | SOS, Safe Home and plate alerts to your contacts |
| Location | The Google Maps link in every alert |
| Contacts | Picking trusted contacts from your phonebook |
| Microphone | Danger-sound and keyword detection (only while auto alerts are on) |
| Camera | Cab plate reader, spy camera check |
| Phone | One-tap calls to helplines, the 112 fallback |

## ⚠️ Limitations: read this

These are the honest gaps. Fixing them is the roadmap.

- **Automatic alerts and Safe Home work only while wosafe is open.** There's no foreground service yet, so Android stops the microphone, the shake listener and the 15-minute timer when the app is closed or the screen locks. The one-tap SOS button always works.
- **SMS needs signal and balance.** wosafe reports failed texts but can't send them without a network.
- **The AI thresholds were tuned on one phone.** They may fire on a loud TV or miss a distant shout on other devices.
- **The spy camera check is a hint, not proof.** Bright lamps can be marked, and a camera that isn't streaming on your Wi-Fi won't show up.
- **The PIN is stored unencrypted in app storage.** It stops accidental cancels, not someone holding your unlocked phone.
- **Not on the Play Store.** Google restricts automatic SMS (`SEND_SMS`) to apps it approves for emergency alerts, so publishing needs that approval first.

## 🛠️ Build from source

Needs Flutter 3.35+ (Dart 3.9) and an Android phone with a SIM (emulators can't send real SMS).

```sh
git clone https://github.com/shaurya-8055/wosafe.git
cd wosafe
flutter pub get
flutter run --release        # on a connected phone
```

The AI models are bundled in `assets/ai/` (YAMNet + its class map) and `assets/models/` (Vosk Hindi).

## 🧪 Tests

```sh
flutter test
```

26 tests cover the logic that decides whether an alert fires:
- phone-number normalisation and the saved-contact format;
- the 10-second countdown (cancel, send now, timeout);
- YAMNet label parsing, the vocal-sum rule, thresholds, resampling and Vosk keyword matching;
- Indian plate parsing, including OCR fixes and BH series;
- spy-check glint detection and subnet scanning;
- the articles list.

## 🗂️ Project layout

| Path | What |
|---|---|
| `lib/sos.dart` | Location link, SMS to contacts, phone normalisation |
| `lib/sos_countdown.dart` | The 10-second countdown before automatic alerts |
| `lib/shake_detector.dart` | Shake detection on the accelerometer |
| `lib/ai/` | YAMNet loader (`sound_ai.dart`) and the pure-Dart rules (`danger_sounds.dart`) |
| `lib/Dashboard/DashWidgets/scream.dart` | Auto alerts screen: one mic stream into YAMNet and Vosk |
| `lib/plate/` | Cab plate reader and parser |
| `lib/HiddenCamera/` | Spy camera check (glints, IR, Wi-Fi RTSP scan) |
| `lib/Dashboard/` | Home, contacts, Safe Home, settings and PIN |
| `lib/blog/` | The 24 built-in articles |
| `test/` | Unit and widget tests |

## 🗺️ Roadmap

- [ ] Foreground service, so auto alerts and Safe Home keep working with the screen off
- [ ] Re-arm after reboot, and survive battery saver
- [ ] Retune the AI thresholds on several phones, with a recorded test set
- [ ] Store the PIN as a salted hash
- [ ] Hindi interface
- [ ] Apply for Google Play's emergency-alert SMS exception, then publish

## 📄 License

MIT licensed. See [LICENSE](LICENSE).

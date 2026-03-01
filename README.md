# ☀️ Sun & Moon Direction Compass 🌙

A beautiful, real-time astronomical compass for Flutter. Track the sun and moon's positions in the sky relative to your heading with high precision using the `suncalc` algorithm.

---

## 📸 Screenshots

<p align="center">
  <img src="screenshots/sun_mode.png" width="400" alt="Sun Mode" />
  <img src="screenshots/moon_mode.png" width="400" alt="Moon Mode" />
</p>

---

## ✨ Features

- **Real-time Tracking**: Live updates for both Sun and Moon positions based on your GPS location.
- **Dynamic Themes**: 
  - ☀️ **Sun Mode**: A bright, clear sky theme that adapts to the day/night cycle.
  - 🌙 **Moon Mode**: A deep space theme with twinkling stars and moon phase details.
- **Advanced Compass**: 
  - Visual tracking of celestial bodies on a 360° compass.
  - Horizon indicators (Sunrise/Sunset azimuths).
  - Relative bearing tracking.
- **Contextual Data**:
  - **Sun**: Altitude, Azimuth, Sunrise & Sunset times.
  - **Moon**: Altitude, Azimuth, Illumination percentage, and Phase name.
- **Fluid UI**: Smooth animations, haptic feedback, and a premium design aesthetic.
- **Adaptive Sky**: The background gradient and "Sky Painter" change dynamically based on the sun's altitude.

---

## 🛠 Tech Stack

- **Flutter**: Cross-platform framework.
- **Provider**: Simple and robust state management.
- **Geolocator & Permission Handler**: For accurate position-based calculations.
- **apsl_sun_calc**: High-precision astronomical algorithms.
- **Flutter Compass**: Real-time device heading integration.

---

## 🚀 Getting Started

1. **Clone the repository**:
   ```bash
   git clone https://github.com/yourusername/sun_direction.git
   cd sun_direction
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Provide Location Permissions**:
   The app requires location access to calculate the sun and moon's positions relative to your coordinates.

4. **Run the app**:
   ```bash
   flutter run
   ```

---

## 🌓 How it works

The app uses your GPS coordinates to determine the current local time and observer position. It then utilizes the **SunCalc** algorithm to compute the exact altitude and azimuth of the Sun and Moon. This data is then mapped onto a custom-painted compass widget that rotates in real-time as you move the device.

---

## 📂 Project Structure

- `lib/core`: Core utilities and constants.
- `lib/features/sun_compass`: The main feature including state, UI, and custom painters.
- `screenshots`: High-resolution images showing the app in action.

---

## 🤝 Contributing

Contributions are welcome! If you have suggestions for new features or improvements, feel free to open an issue or submit a pull request.

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.


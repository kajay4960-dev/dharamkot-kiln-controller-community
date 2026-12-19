# Installation

## Run the demo app (no hardware)

1. Install Flutter (stable channel): https://docs.flutter.dev/get-started/install
2. Then:

```bash
git clone <this repository>
cd dharamkot-kiln-controller-community/flutter/example_app
flutter pub get
flutter run -d chrome
```

Press **Start simulation**. About ten hours of firing play in a minute.

## Use the packages in your own app

The packages are not on pub.dev yet. Use a path or Git dependency:

```yaml
dependencies:
  kiln_modbus:
    git:
      url: <this repository's URL>
      path: flutter/kiln_modbus
```

## ESP32 examples

1. Install PlatformIO: https://platformio.org/install/cli
2. Connect an ESP32-S3 dev board by USB.
3. See `esp32-examples/README.md`.

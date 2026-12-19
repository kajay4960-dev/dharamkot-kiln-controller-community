# Example app (simulation)

A kiln dashboard running on a **simulated** kiln. It opens no serial port,
socket or Bluetooth connection.

```bash
flutter pub get
flutter run -d chrome
```

To try it on a phone or desktop, add that platform first, for example
`flutter create . --platforms=android,ios,macos`.

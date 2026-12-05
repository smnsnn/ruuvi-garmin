# Ruuvi Garmin — Venu 2 Plus

Two independent Garmin Connect IQ projects for reading the ambient temperature and humidity broadcast by a RuuviTag Pro 3-in-1 over Bluetooth Low Energy.

**No phone, gateway, internet connection, subscription or manual Bluetooth pairing is required while reading the sensor.**

[Italiano](docs/README.it.md) · [Build instructions](docs/BUILD.md) · [Release notes](release/v1.0.0/NOTES.md)

## Applications

| Project | Type | Features |
|---|---|---|
| **Ruuvi BLE** | Watch app | Temperature in °C, relative humidity, battery voltage, motion counter and signal strength |
| **Ruuvi Temp** | Data field | Ambient temperature in native Garmin activities (cycling, hiking, walking, running and other compatible profiles); custom temperature and humidity FIT records |

Both target the **Garmin Venu 2 Plus** (`venu2plus`) using the Ruuvi RAWv2 (format 5) advertisement. The first compatible sensor received is selected for the current session. Stale data are indicated after 20 seconds. These are independent apps and can coexist.

## Installation

1. Download [RuuviBLE.prg](release/v1.0.0/RuuviBLE.prg) or [RuuviTemp.prg](release/v1.0.0/RuuviTemp.prg). [SHA-256 checksums](release/v1.0.0/SHA256SUMS.txt) are available for verification.
2. Connect the watch using its USB data cable. On macOS an MTP file manager such as [OpenMTP](https://openmtp.ganeshrvel.com/) may be needed; close Garmin Express first.
3. Copy the PRG into `GARMIN/APPS` and safely disconnect.
4. Open **Ruuvi BLE** from the watch's application list. For **Ruuvi Temp**, go to Settings → Activities & Apps → choose an activity → Data Screens → Edit Data Fields → Connect IQ → Ruuvi Temp.
5. Keep the RuuviTag nearby and wait for the first reading.

Ruuvi Temp supersedes the earlier Ruuvi Bike prototype (same application ID). Remove the old prototype before installing Ruuvi Temp. Do not remove Ruuvi BLE.

## Status and limitations

- Ruuvi BLE: compiled and confirmed working by the owner on the actual watch and sensor.
- Ruuvi Temp: compiled successfully; live activity reception and FIT recording still need physical testing.
- Only RAWv2 advertisements are supported; no historical sensor-memory synchronization.
- FIT custom fields are intended for recording to the activity file. Garmin Connect charts may require publication in the Connect IQ Store; USB installation alone does not guarantee them.
- This is an independent project, not affiliated with or endorsed by Garmin or Ruuvi.

## Source layout

```
apps/ruuvi-ble/         Watch application (Monkey C)
apps/ruuvi-temp/        Connect IQ activity data field (Monkey C)
docs/                   Build and installation instructions
scripts/build.sh        Builds both PRGs with your own developer key
release/v1.0.0/         Compiled PRGs and checksums
```

## References

- [Garmin Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/)
- [Venu 2 Plus device reference](https://developer.garmin.com/connect-iq/device-reference/venu2plus/)
- [Garmin BLE API](https://developer.garmin.com/connect-iq/api-docs/Toybox/BluetoothLowEnergy.html)
- [Ruuvi RAWv2 protocol](https://docs.ruuvi.com/communication/bluetooth-advertisements/data-format-5-rawv2)

## License

[MIT](LICENSE).

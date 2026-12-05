# Ruuvi Garmin — Venu 2 Plus

Independent Garmin Connect IQ applications for receiving ambient temperature and humidity from a RuuviTag Pro 3-in-1 via Bluetooth Low Energy. No subscription, phone, gateway, internet or manual pairing is required while reading the sensor.

## Downloads — v1.0.0

- [RuuviBLE.prg](RuuviBLE.prg) — standalone watch app: temperature, humidity, battery voltage, movement count and RSSI.
- [RuuviTemp.prg](RuuviTemp.prg) — activity data field for cycling, hiking, walking, running and compatible Garmin profiles. Shows ambient temperature and contributes custom temperature and humidity FIT records.
- [Complete source project (ZIP)](ruuvi-garmin-github.zip) — both Monkey C projects, bilingual documentation, build script, PRGs and SHA-256 checksums. Extract the archive to explore the full source tree and compile using your own developer key.

## Installation

Connect the Garmin via USB and copy the selected PRG into GARMIN/APPS. On macOS use [OpenMTP](https://openmtp.ganeshrvel.com/) if necessary (close Garmin Express first). Disconnect safely.

Open Ruuvi BLE from the applications list. To use Ruuvi Temp, navigate to Settings → Activities & Apps → select your activity → Data Screens → Edit Data Fields → Connect IQ → Ruuvi Temp.

## Italiano

Copia i file PRG nella cartella GARMIN/APPS attraverso USB. Su Mac puoi usare OpenMTP. Ruuvi BLE è l'app autonoma; Ruuvi Temp si aggiunge ai campi dati delle attività Bici, Escursionismo, Corsa e altre attività compatibili. Nel file ZIP è presente il progetto completo con istruzioni di compilazione in Monkey C.

## Compatibility and status

Target: Garmin Venu 2 Plus (venu2plus), Ruuvi RAWv2 format 5. Ruuvi BLE was confirmed working on the actual watch. Ruuvi Temp was compiled successfully but requires live activity testing. Custom Garmin Connect charts may require Connect IQ Store publication. No signing keys are included.

[MIT License](LICENSE). Independent project; not affiliated with Garmin or Ruuvi.

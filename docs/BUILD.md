# Build instructions

Install the official Garmin Connect IQ SDK Manager, SDK 9.3.0 (or a compatible newer release) and the Venu 2 Plus device definition. Install Visual Studio Code and Garmin's Monkey C extension if you prefer a graphical workflow.

Generate your own private developer key using the Monkey C extension (Generate Developer Key), or the official command-line workflow:

```sh
openssl genrsa -out developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt
```

Keep keys outside the repository. Never upload them to GitHub. The prebuilt release binaries were signed at compilation; the original signing key is not distributed. A build signed with your own key may require uninstalling the earlier sideloaded version before installing the new one.

## Both projects

Run from the repository root:

```sh
export CIQ_SDK="/absolute/path/to/connectiq-sdk"
export CIQ_KEY="/absolute/path/to/developer_key.der"
./scripts/build.sh
```

Or open either app folder in VS Code, select Monkey C: Build for Device and choose Venu 2 Plus. Result: PRG files ready to copy to GARMIN/APPS.

## Validation checklist

- Ruuvi BLE: check temperature/humidity against Ruuvi Station, negative temperatures if possible, and signal loss.
- Ruuvi Temp: add the field to Bike or Hiking; verify live readings, switch pages, start/stop and save a short activity; verify stale indication and Bici/Escursionismo compatibility.
- Export the original FIT file and inspect developer fields `ruuvi_temperature` and `ruuvi_humidity` using a FIT reader.
- Garmin Connect chart display requires metadata typically supplied by a Connect IQ Store publication; GitHub publication alone is not equivalent.

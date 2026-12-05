# Pubblicazione su GitHub

1. Estrai lo ZIP. Apri la cartella ruuvi-garmin.
2. Su GitHub crea un repository vuoto (es. ruuvi-garmin). Scegli visibilità pubblica o privata; non inizializzarlo con README o licenza se vuoi caricare questo progetto.
3. La licenza MIT è già inclusa.
4. Da Terminale nella cartella estratta:

```sh
git init -b main
git add .
git commit -m "Initial release: Ruuvi BLE and Ruuvi Temp"
git remote add origin https://github.com/TUO-USERNAME/ruuvi-garmin.git
git push -u origin main
```

5. Facoltativo: crea una Release v1.0.0 su GitHub e allega i due file PRG e SHA256SUMS.txt contenuti in release/v1.0.0.

Pubblicare il repository non pubblica automaticamente le app su Garmin Connect IQ Store.
Prima di pubblicare, verifica il contenuto. Non caricare chiavi private.

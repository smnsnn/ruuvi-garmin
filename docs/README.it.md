# Ruuvi Garmin — guida italiana

Il progetto contiene due applicazioni indipendenti per Garmin Venu 2 Plus:

- **Ruuvi BLE**: app autonoma con temperatura, umidità, tensione batteria, movimenti e potenza del segnale.
- **Ruuvi Temp**: campo dati per le attività originali Garmin (bici, escursione, corsa, camminata e altri profili compatibili). Mostra la temperatura ambientale e predispone la registrazione di temperatura e umidità nel file FIT.

## Installazione

Scarica i file PRG da [release/v1.0.0](../release/v1.0.0). Collega l'orologio via USB. Sul Mac usa OpenMTP se il Garmin non compare nel Finder. Chiudi prima Garmin Express. Copia i PRG desiderati in `GARMIN/APPS` e scollega.

Per Ruuvi BLE: apri l'app dal menu delle applicazioni.
Per Ruuvi Temp: Impostazioni → Attività e app → scegli attività → Schermate dati → Modifica campi dati → Connect IQ → Ruuvi Temp.

Il campo Ruuvi Temp sostituisce la precedente variante Ruuvi Bike; non eliminare Ruuvi BLE. La lettura Bluetooth è automatica, senza pairing. Il sensore deve trasmettere RAWv2; il campo mostra -- se il dato non è disponibile o è vecchio di oltre 20 secondi.

## Stato

Ruuvi BLE è stato verificato dall'utente sul suo orologio. Ruuvi Temp è compilato ma necessita di prova durante una vera attività; i grafici Garmin Connect possono richiedere pubblicazione sullo store.
Le istruzioni di compilazione sono in [BUILD.md](BUILD.md). Nessun file con chiavi private o credenziali viene distribuito.

Progetto indipendente, non ufficiale.

Licenza: [MIT](../LICENSE).

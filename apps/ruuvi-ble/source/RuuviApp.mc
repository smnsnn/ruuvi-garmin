import Toybox.Application;
import Toybox.BluetoothLowEnergy;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

class RuuviApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        var view = new RuuviView();
        return [view, new RuuviInput(view)];
    }
}

// Ruuvi RAWv2, manufacturer 0x0499. No pairing or GATT writes.
class RuuviReading {
    var temperature = null;
    var humidity = null;
    var battery = null;
    var movement = null;
    var mac = "";

    function initialize(data as Lang.ByteArray) {
        var t = word(data, 1);
        if (t != 0x8000) {
            if (t >= 32768) { t -= 65536; }
            temperature = t * 0.005;
        }
        var h = word(data, 3);
        if (h != 65535) { humidity = h * 0.0025; }
        var p = word(data, 13) >> 5;
        if (p != 2047) { battery = 1.6 + p / 1000.0; }
        if (data[15] != 255) { movement = data[15]; }
        for (var i = 18; i < 24; i += 1) {
            mac += data[i].format("%02X");
        }
    }

    function word(data as Lang.ByteArray, offset as Lang.Number) as Lang.Number {
        return (data[offset] << 8) | data[offset + 1];
    }
}

class RuuviScan extends BluetoothLowEnergy.BleDelegate {
    var target;
    function initialize(view) {
        BleDelegate.initialize();
        target = view;
    }

    function onScanResults(results as BluetoothLowEnergy.Iterator) as Void {
        for (var result = results.next(); result != null; result = results.next()) {
            var scan = result as BluetoothLowEnergy.ScanResult;
            // Iterate company IDs: avoids assumptions on absent manufacturer fields.
            var entries = scan.getManufacturerSpecificDataIterator();
            for (var item = entries.next(); item != null; item = entries.next()) {
                var entry = item as Lang.Dictionary;
                if (entry[:companyId] != 0x0499) { continue; }
                var data = entry[:data] as Lang.ByteArray?;
                if (data != null && data.size() == 24 && data[0] == 5) {
                    target.acceptReading(new RuuviReading(data), scan.getRssi());
                }
            }
        }
    }

    function onScanStateChange(state as BluetoothLowEnergy.ScanState, status as BluetoothLowEnergy.Status) as Void {
        target.scanChanged(state, status);
    }
}

class RuuviInput extends WatchUi.BehaviorDelegate {
    var target;
    function initialize(view) {
        BehaviorDelegate.initialize();
        target = view;
    }

    function onSelect() as Boolean {
        target.resetScan();
        return true;
    }

    function onTap(clickEvent as WatchUi.ClickEvent) as Boolean {
        target.resetScan();
        return true;
    }
}

class RuuviView extends WatchUi.View {
    var scanner;
    var ticker;
    var selected = null;
    var reading = null;
    var rssi = 0;
    var lastTime = 0;
    var scanError = false;
    var active = false;

    function initialize() {
        View.initialize();
        scanner = new RuuviScan(self);
        ticker = new Timer.Timer();
    }

    function onShow() as Void {
        active = true;
        resetScan();
        ticker.start(method(:tick), 1000, true);
    }

    function onHide() as Void {
        active = false;
        ticker.stop();
        try {
            BluetoothLowEnergy.setScanState(BluetoothLowEnergy.SCAN_STATE_OFF);
        } catch (e) {
            // Leaving the app must not cause a crash on busy BLE hardware.
        }
    }

    function resetScan() {
        reading = null;
        selected = null;
        scanError = false;
        if (active) {
            try {
                BluetoothLowEnergy.setDelegate(scanner);
                BluetoothLowEnergy.setScanState(BluetoothLowEnergy.SCAN_STATE_SCANNING);
            } catch (e) { scanError = true; }
        }
        WatchUi.requestUpdate();
    }

    function scanChanged(state, status) {
        if (!active) { return; }
        if (status != BluetoothLowEnergy.STATUS_SUCCESS) {
            scanError = true;
        } else if (state == BluetoothLowEnergy.SCAN_STATE_SCANNING) {
            scanError = false;
        }
        WatchUi.requestUpdate();
    }

    function acceptReading(value, signal) {
        if (!active) { return; }
        if (selected == null) { selected = value.mac; }
        if (!selected.equals(value.mac)) { return; }
        reading = value;
        rssi = signal;
        lastTime = System.getTimer();
        scanError = false;
        WatchUi.requestUpdate();
    }

    function tick() as Void {
        if (active) { WatchUi.requestUpdate(); }
    }

    function line(dc, y, font, color, value) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth()/2, y, font, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var accent = 0x71E5D5;
        var muted = 0xAAB6BD;
        line(dc, 57, Graphics.FONT_XTINY, accent, "RUUVI  /  BLE");
        if (reading == null) {
            line(dc, 164, Graphics.FONT_MEDIUM, Graphics.COLOR_WHITE, scanError ? "Bluetooth occupato" : "Ricerca sensore");
            line(dc, 210, Graphics.FONT_SMALL, muted, scanError ? "Tocca per riprovare" : "Avvicina il RuuviTag");
            line(dc, 280, Graphics.FONT_XTINY, muted, "Nessun abbinamento");
            line(dc, 308, Graphics.FONT_XTINY, muted, "necessario");
            return;
        }
        var age = (System.getTimer() - lastTime) / 1000;
        if (age < 0) { age = 0; }
        var stale = age > 20;
        var t = reading.temperature == null ? "--" : reading.temperature.format("%.1f");
        var h = reading.humidity == null ? "--" : reading.humidity.format("%.1f");
        var v = reading.battery == null ? "--" : reading.battery.format("%.2f");
        var m = reading.movement == null ? "--" : reading.movement.toString();
        var color = stale ? muted : Graphics.COLOR_WHITE;
        line(dc, 87, Graphics.FONT_XTINY, muted, "TEMPERATURA");
        line(dc, 135, Graphics.FONT_LARGE, color, t + " °C");
        dc.setColor(0x31454B, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(80, 183, 336, 183);
        line(dc, 206, Graphics.FONT_XTINY, muted, "UMIDITA");
        line(dc, 246, Graphics.FONT_LARGE, color, h + " %");
        line(dc, 290, Graphics.FONT_XTINY, muted, "Batteria " + v + " V  |  Mov. " + m);
        line(dc, 320, Graphics.FONT_XTINY, stale || scanError ? 0xFFAA55 : accent, stale ? "Segnale perso" : (scanError ? "Scan interrotto" : "BLE  " + rssi + " dBm"));
        line(dc, 348, Graphics.FONT_XTINY, muted, stale ? "Ultimo dato " + age + " s fa" : "Tocca per cercare");
    }
}

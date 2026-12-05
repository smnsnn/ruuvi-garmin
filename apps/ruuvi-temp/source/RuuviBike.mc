import Toybox.Application;
import Toybox.Activity;
import Toybox.BluetoothLowEnergy;
import Toybox.FitContributor;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

class RuuviBikeApp extends Application.AppBase {
    var field = null;
    function initialize() {
        AppBase.initialize();
    }
    function getInitialView() {
        field = new RuuviBikeField();
        return [field];
    }
    function onStop(state as Dictionary?) as Void {
        if (field != null) { field.shutdown(); }
    }
}

class RuuviBikeField extends WatchUi.SimpleDataField {
    var scanner;
    var selected = null;
    var reading = null;
    var lastTime = 0;
    var lastAttempt = null;
    var scanning = false;
    var closed = false;
    var tempField = null;
    var humField = null;
    var invalidFloat;
    var lastRecorded = null;
    var invalidWritten = false;

    function initialize() {
        SimpleDataField.initialize();
        label = "Ruuvi °C";
        scanner = new RuuviScan(self);
        // The FIT invalid float value is all bits set, not a fabricated temperature.
        var invalidBytes = [255,255,255,255]b;
        invalidFloat = invalidBytes.decodeNumber(Lang.NUMBER_FORMAT_FLOAT, {:offset=>0});
        try {
            tempField = createField("ruuvi_temperature", 0, FitContributor.DATA_TYPE_FLOAT, {:mesgType=>FitContributor.MESG_TYPE_RECORD, :units=>"C"});
            humField = createField("ruuvi_humidity", 1, FitContributor.DATA_TYPE_FLOAT, {:mesgType=>FitContributor.MESG_TYPE_RECORD, :units=>"%"});
        } catch (e) {
            // A FIT capacity problem must not prevent live temperature display.
        }
    }

    function scanChanged(state, status) {
        scanning = !closed && status == BluetoothLowEnergy.STATUS_SUCCESS && state == BluetoothLowEnergy.SCAN_STATE_SCANNING;
    }

    function acceptReading(value, signal) {
        if (closed || value.temperature == null) { return; }
        if (selected == null) { selected = value.mac; }
        if (!selected.equals(value.mac)) { return; }
        reading = value;
        lastTime = System.getTimer();
        scanning = true;
    }

    function startScan(now) {
        lastAttempt = now;
        try {
            BluetoothLowEnergy.setDelegate(scanner);
            BluetoothLowEnergy.setScanState(BluetoothLowEnergy.SCAN_STATE_SCANNING);
            scanning = true;
        } catch (e) { scanning = false; }
    }

    function shutdown() {
        closed = true;
        try { BluetoothLowEnergy.setScanState(BluetoothLowEnergy.SCAN_STATE_OFF); } catch (e) {}
    }

    function writeFields(value) {
        try {
            if (tempField != null) {
                tempField.setData(value == null || value.temperature == null ? invalidFloat : value.temperature.toFloat());
            }
            if (humField != null) {
                humField.setData(value == null || value.humidity == null ? invalidFloat : value.humidity.toFloat());
            }
        } catch (e) {
            // Keep the native activity and display operating if FIT write is refused.
        }
    }

    // Called during the activity even when a different data page is visible.
    function compute(info as Activity.Info) as Lang.Numeric or Time.Duration or String or Null {
        if (closed) { return "--"; }
        var now = System.getTimer();
        var fresh = reading != null && now - lastTime >= 0 && now - lastTime <= 20000;
        if ((!scanning || !fresh) && (lastAttempt == null || now - lastAttempt >= 10000 || now < lastAttempt)) {
            startScan(now);
        }
        if (!fresh) {
            if (!invalidWritten) { writeFields(null); invalidWritten = true; }
            lastRecorded = null;
            return "--";
        }
        if (lastRecorded != lastTime || invalidWritten) {
            writeFields(reading);
            lastRecorded = lastTime;
            invalidWritten = false;
        }
        return reading.temperature.format("%.1f");
    }
}

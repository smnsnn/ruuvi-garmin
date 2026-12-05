import Toybox.BluetoothLowEnergy;
import Toybox.Lang;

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


import Toybox.Complications;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

class AnthraciteDelegate extends WatchUi.WatchFaceDelegate {
    function initialize() {
        WatchFaceDelegate.initialize();
    }

    function onPress(event) {
        var coordinates = event.getCoordinates();
        var x = coordinates[0];
        var y = coordinates[1];
        var center = DialStyle.CENTER;

        if (Math.abs(x - center) <= 56 && Math.abs(y - DialStyle.WEATHER_Y) <= 37) {
            return openComplication(Complications.COMPLICATION_TYPE_CURRENT_WEATHER);
        }
        if (Math.abs(x - DialStyle.STEPS_X) <= 60 && Math.abs(y - center) <= 39) {
            return openComplication(Complications.COMPLICATION_TYPE_STEPS);
        }
        var dx = x - center;
        var dy = y - DialStyle.BATTERY_Y;
        var radius = DialStyle.BATTERY_RADIUS;
        if (dx * dx + dy * dy <= radius * radius) {
            return openComplication(Complications.COMPLICATION_TYPE_BODY_BATTERY);
        }
        return false;
    }

    private function openComplication(type) {
        try {
            Complications.exitTo(new Complications.Id(type));
            return true;
        } catch (e instanceof Lang.InvalidValueException) {
            return false;
        } catch (e instanceof System.AppNotInstalledException) {
            return false;
        }
    }
}
import Toybox.ActivityMonitor;
import Toybox.Complications;
import Toybox.Math;
import Toybox.SensorHistory;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Weather;

class FaceData {
    private const DAYS = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];

    var date = "";
    var steps = "--";
    var stepProgress = 0.0;
    var battery = "--";
    var batteryProgress = 0.0;
    var temperature = "--°C";
    var condition = null;
    private var _minute = null;
    private var _weatherNeedsRefresh = true;

    function refresh(now) {
        var minute = now.value() / 60;
        if (_minute != minute) {
            _minute = minute;
            refreshDailyData(now);
            _weatherNeedsRefresh = true;
        }
        if (_weatherNeedsRefresh) {
            refreshWeather();
            _weatherNeedsRefresh = false;
        }
    }

    function invalidateWeather() {
        _weatherNeedsRefresh = true;
    }

    private function refreshDailyData(now) {
        var today = Gregorian.info(now, Time.FORMAT_SHORT);
        date = dateLabel(today);

        var activity = ActivityMonitor.getInfo();
        var count = activity.steps;
        var goal = activity.stepGoal;
        steps = count == null ? "--" : count.toString();
        stepProgress = count != null && goal != null && goal > 0
            ? clampProgress(count.toFloat() / goal) : 0.0;

        battery = "--";
        batteryProgress = 0.0;
        if (SensorHistory has :getBodyBatteryHistory) {
            var history = SensorHistory.getBodyBatteryHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
            if (history != null) {
                var sample = history.next();
                if (sample != null && sample.data != null && sample.data >= 0 && sample.data <= 100) {
                    battery = sample.data.toNumber().toString();
                    batteryProgress = clampProgress(sample.data.toFloat() / 100);
                }
            }
        }

    }

    private function refreshWeather() {
        var currentTemperature = systemTemperature();
        condition = null;
        if (Weather has :getCurrentConditions) {
            var weather = Weather.getCurrentConditions();
            if (weather != null) {
                condition = weather.condition;
                if (currentTemperature == null) {
                    currentTemperature = weather.temperature;
                }
            }
        }
        temperature = currentTemperature == null
            ? "--°C" : Math.round(currentTemperature).toNumber().toString() + "°C";
    }

    private function systemTemperature() {
        try {
            var id = new Complications.Id(Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE);
            return Complications.getComplication(id).value;
        } catch (e instanceof Complications.ComplicationNotFoundException) {
            return null;
        }
    }

    function dateLabel(today) {
        return DAYS[today.day_of_week - 1] + " " + today.day.toString();
    }

    private function clampProgress(value) {
        if (value > 1.0) {
            return 1.0;
        }
        return value;
    }
}

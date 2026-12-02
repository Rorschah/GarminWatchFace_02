import Toybox.Graphics;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

class AnthraciteView extends WatchUi.WatchFace {
    private var _data;
    private var _dial;
    private var _dialPhase;
    private var _indexFont;
    private var _fieldFont;
    private var _dateFont;
    private var _asleep = false;

    function initialize() {
        WatchFace.initialize();
        _data = new FaceData();
        _indexFont = Graphics.getVectorFont({:face => "RobotoCondensedBold", :size => DialStyle.INDEX_SIZE});
        _fieldFont = Graphics.getVectorFont({:face => "RobotoRegular", :size => DialStyle.FIELD_SIZE});
        _dateFont = Graphics.getVectorFont({:face => "RobotoRegular", :size => DialStyle.DATE_SIZE});
    }

    function onUpdate(dc) {
        var clock = System.getClockTime();
        var phase = clock.min % 4;
        var shiftX = phase % 2 == 0 ? -2 : 2;
        var shiftY = phase < 2 ? -2 : 2;
        var rimX = DialStyle.CENTER + shiftX;
        var rimY = DialStyle.CENTER + shiftY;
        var inset = 2 + phase % 2;
        var x = DialStyle.CENTER + shiftX * 3;
        var y = DialStyle.CENTER + shiftY * 3;
        if (_asleep) {
            var today = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
            FaceArt.drawAlwaysOn(dc, clock, _data.dateLabel(today), _indexFont, _dateFont, rimX, rimY, inset, x, y);
            return;
        }

        if (_dial == null) {
            _dial = Graphics.createBufferedBitmap({:width => DialStyle.SIZE, :height => DialStyle.SIZE}).get();
        }
        if (_dialPhase != phase) {
            FaceArt.drawDial(_dial.getDc(), _indexFont, rimX, rimY, inset);
            _dialPhase = phase;
        }
        dc.drawBitmap(0, 0, _dial);
        dc.setAntiAlias(true);
        var now = Time.now();
        _data.refresh(now);
        FaceArt.drawProgress(dc, _data);
        FaceArt.drawHands(dc, clock, x, y, false);
        FaceArt.drawFields(dc, _data, _fieldFont, _dateFont, x, y);
    }

    function onEnterSleep() {
        _asleep = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() {
        _asleep = false;
        _data.invalidateWeather();
        WatchUi.requestUpdate();
    }
}

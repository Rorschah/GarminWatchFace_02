import Toybox.Graphics;
import Toybox.Math;
import Toybox.Weather;

module FaceArt {
    const C = DialStyle.CENTER;
    const CENTERED = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

    function ink(dc, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
    }

    function dialInk(dc, color, dimmed) {
        ink(dc, dimmed ? ((color >> 1) & 0x7F7F7F) : color);
    }

    function blank(dc, color) {
        dc.setColor(color, color);
        dc.clear();
    }

    function drawDial(dc, indexFont, rimX, rimY, inset) {
        blank(dc, DialStyle.BLACK);
        dc.setAntiAlias(true);
        ink(dc, DialStyle.RIM);
        dc.fillCircle(C, C, 225);
        ink(dc, DialStyle.DIAL);
        dc.fillCircle(C, C, 182);
        dc.setPenWidth(1);
        for (var radius = 7; radius < 181; radius += 4) {
            ink(dc, DialStyle.GROOVE_SHADOW);
            dc.drawCircle(C, C, radius + 1);
            ink(dc, DialStyle.GROOVE_EDGE);
            dc.drawCircle(C, C, radius);
            ink(dc, DialStyle.GROOVE_LIGHT);
            dc.drawArc(C, C, radius, Graphics.ARC_CLOCKWISE, 164, 47);
        }
        ink(dc, DialStyle.EDGE);
        dc.drawCircle(C, C, 183);
        dc.drawCircle(C, C, 217);

        drawIndices(dc, rimX, rimY, inset, indexFont, false);

        drawBatteryRecess(dc);
        ink(dc, DialStyle.TRACK);
        dc.setPenWidth(7);
        dc.drawArc(C, C, DialStyle.STEPS_ARC_RADIUS, Graphics.ARC_CLOCKWISE,
            DialStyle.STEPS_ARC_START, DialStyle.STEPS_ARC_END);
    }

    function drawIndices(dc, x, y, inset, font, dimmed) {
        for (var i = 0; i < 60; i++) {
            var major = i % 5 == 0;
            var angle = i * Math.PI / 30;
            dialInk(dc, DialStyle.INDEX, dimmed);
            dc.setPenWidth(major ? 4 : 1);
            radialLine(dc, x, y, angle, (major ? 208 : 213) - inset, 224 - inset);
            if (major) {
                var hour = i == 0 ? 12 : i / 5;
                dialInk(dc, DialStyle.TEXT, dimmed);
                var rotation = i >= 45 ? 360 - i * 6 : -i * 6;
                if (i > 15 && i < 45) {
                    rotation += 180;
                }
                dc.drawAngledText(x + Math.sin(angle) * (191 - inset), y - Math.cos(angle) * (191 - inset),
                    font, hour.format("%02d"), CENTERED, rotation);
            }
        }

    }

    function drawBatteryRecess(dc) {
        var recessY = DialStyle.BATTERY_Y;
        var recessRadius = DialStyle.BATTERY_RADIUS;
        ink(dc, DialStyle.RECESS_SHADOW);
        dc.fillCircle(C, recessY, recessRadius + 1);
        ink(dc, DialStyle.RECESS);
        dc.fillCircle(C, recessY + 1, recessRadius - 2);
        dc.setPenWidth(1);
        ink(dc, DialStyle.EDGE);
        dc.drawCircle(C, recessY, recessRadius + 1);
        ink(dc, DialStyle.RECESS_LIGHT);
        dc.drawArc(C, recessY, recessRadius, Graphics.ARC_CLOCKWISE, 350, 190);
        ink(dc, DialStyle.RECESS_SHADOW);
        dc.setPenWidth(2);
        dc.drawArc(C, recessY, recessRadius - 3, Graphics.ARC_CLOCKWISE, 170, 35);

    }

    function drawProgress(dc, data) {
        ink(dc, DialStyle.BLUE);
        var sweep = Math.round((DialStyle.STEPS_ARC_START - DialStyle.STEPS_ARC_END) * data.stepProgress);
        if (sweep >= 1) {
            dc.setPenWidth(6);
            dc.drawArc(C, C, DialStyle.STEPS_ARC_RADIUS, Graphics.ARC_CLOCKWISE,
                DialStyle.STEPS_ARC_START, DialStyle.STEPS_ARC_START - sweep);
        }
        if (data.batteryProgress > 0) {
            dc.setPenWidth(2);
            if (data.batteryProgress >= 1.0) {
                dc.drawCircle(C, DialStyle.BATTERY_Y, DialStyle.BATTERY_RADIUS - 6);
            } else {
                dc.drawArc(C, DialStyle.BATTERY_Y, DialStyle.BATTERY_RADIUS - 6,
                    Graphics.ARC_CLOCKWISE, 90, 90 - 360 * data.batteryProgress);
            }
        }
    }

    function drawFields(dc, data, fieldFont, dateFont, x, y) {
        weatherIcon(dc, C, DialStyle.WEATHER_Y - 15, data.condition);
        label(dc, C, DialStyle.WEATHER_Y + 14, data.temperature, fieldFont, false);

        footprint(dc, DialStyle.STEPS_X, C - 15);
        label(dc, DialStyle.STEPS_X, C + 18, data.steps, fieldFont, false);
        drawDate(dc, x, y, data.date, dateFont, false);

        bodyBatteryIcon(dc, C, DialStyle.BATTERY_Y - 14);
        label(dc, C, DialStyle.BATTERY_Y + 15, data.battery, fieldFont, false);
    }

    function drawDate(dc, x, y, date, font, dimmed) {
        label(dc, x + DialStyle.DATE_X - C, y + 4, date, font, dimmed);
    }

    function label(dc, x, y, value, font, dimmed) {
        dialInk(dc, DialStyle.SHADOW, dimmed);
        dc.drawText(x - 1, y, font, value, CENTERED);
        dc.drawText(x + 1, y, font, value, CENTERED);
        dc.drawText(x, y - 1, font, value, CENTERED);
        dc.drawText(x, y + 1, font, value, CENTERED);
        dialInk(dc, DialStyle.TEXT, dimmed);
        dc.drawText(x, y, font, value, CENTERED);
    }

    function weatherIcon(dc, x, y, condition) {
        if (condition == null || condition == Weather.CONDITION_UNKNOWN) {
            return;
        }
        ink(dc, DialStyle.SHADOW);
        dc.setPenWidth(5);
        weatherGlyph(dc, x, y, condition);
        ink(dc, DialStyle.INDEX);
        dc.setPenWidth(2);
        weatherGlyph(dc, x, y, condition);
    }

    function weatherGlyph(dc, x, y, condition) {
        switch (condition) {
        case Weather.CONDITION_CLEAR:
            dc.drawCircle(x, y, 6);
            for (var ray = 0; ray < 8; ray++) {
                radialLine(dc, x, y, ray * Math.PI / 4, 9, 12);
            }
            break;
        case Weather.CONDITION_PARTLY_CLOUDY:
        case Weather.CONDITION_PARTLY_CLEAR:
            dc.drawArc(x + 4, y - 4, 8, Graphics.ARC_CLOCKWISE, 180, 0);
            cloud(dc, x - 3, y + 2);
            break;
        case Weather.CONDITION_FOG:
        case Weather.CONDITION_HAZE:
            dc.drawLine(x - 12, y - 5, x + 7, y - 5);
            dc.drawLine(x - 8, y, x + 12, y);
            dc.drawLine(x - 12, y + 5, x + 7, y + 5);
            break;
        case Weather.CONDITION_RAIN:
        case Weather.CONDITION_LIGHT_RAIN:
        case Weather.CONDITION_HEAVY_RAIN:
        case Weather.CONDITION_SHOWERS:
        case Weather.CONDITION_CLOUDY_CHANCE_OF_RAIN:
        case Weather.CONDITION_RAIN_SNOW:
            cloud(dc, x, y - 3);
            dc.drawLine(x - 4, y + 5, x - 7, y + 10);
            dc.drawLine(x + 4, y + 5, x + 1, y + 10);
            break;
        case Weather.CONDITION_SNOW:
        case Weather.CONDITION_LIGHT_SNOW:
        case Weather.CONDITION_HEAVY_SNOW:
        case Weather.CONDITION_CLOUDY_CHANCE_OF_SNOW:
            for (var branch = 0; branch < 6; branch++) {
                radialLine(dc, x, y, branch * Math.PI / 3, 0, 10);
            }
            break;
        case Weather.CONDITION_THUNDERSTORMS:
            cloud(dc, x, y - 4);
            dc.drawLine(x + 1, y + 3, x - 3, y + 8);
            dc.drawLine(x - 3, y + 8, x + 2, y + 8);
            dc.drawLine(x + 2, y + 8, x - 1, y + 13);
            break;
        default:
            cloud(dc, x, y);
            break;
        }
    }

    function cloud(dc, x, y) {
        dc.drawArc(x - 6, y, 5, Graphics.ARC_CLOCKWISE, 220, 100);
        dc.drawArc(x, y - 2, 6, Graphics.ARC_CLOCKWISE, 162, 15);
        dc.drawArc(x + 7, y + 1, 4, Graphics.ARC_CLOCKWISE, 110, -90);
        dc.drawLine(x - 9, y + 5, x + 7, y + 5);
    }

    function footprint(dc, x, y) {
        ink(dc, DialStyle.SHADOW);
        dc.fillEllipse(x - 13, y - 9, 10, 15);
        dc.fillEllipse(x + 1, y - 13, 10, 15);
        dc.fillCircle(x - 7, y + 10, 4);
        dc.fillCircle(x + 7, y + 6, 4);
        ink(dc, DialStyle.INDEX);
        dc.fillEllipse(x - 12, y - 8, 8, 13);
        dc.fillEllipse(x + 2, y - 12, 8, 13);
        dc.fillCircle(x - 7, y + 10, 3);
        dc.fillCircle(x + 7, y + 6, 3);
    }

    function bodyBatteryIcon(dc, x, y) {
        ink(dc, DialStyle.SHADOW);
        dc.setPenWidth(6);
        bodyBatteryGlyph(dc, x, y);

        ink(dc, DialStyle.BLUE);
        dc.setPenWidth(3);
        bodyBatteryGlyph(dc, x, y);
        dc.fillCircle(x, y, 3);
    }

    function bodyBatteryGlyph(dc, x, y) {
        dc.drawArc(x, y, 11, Graphics.ARC_CLOCKWISE, 108, 38);
        dc.drawArc(x, y, 11, Graphics.ARC_CLOCKWISE, 165, 121);
        dc.drawArc(x, y, 11, Graphics.ARC_CLOCKWISE, 214, 180);
        dc.drawArc(x, y, 11, Graphics.ARC_CLOCKWISE, 250, 229);
        dc.drawLine(x - 7, y, x - 2, y + 5);
        dc.drawLine(x + 7, y, x + 2, y + 5);
        dc.fillPolygon([[x - 3, y + 4], [x + 3, y + 4], [x + 2, y + 11], [x - 2, y + 11]]);
    }

    function drawHands(dc, clock, x, y, dimmed) {
        var hour = (clock.hour % 12 + clock.min / 60.0) * Math.PI / 6;
        var minute = clock.min * Math.PI / 30;

        silverHand(dc, x, y, hour, DialStyle.HOUR_LENGTH, 8, dimmed);
        silverHand(dc, x, y, minute, DialStyle.MINUTE_LENGTH, 6, dimmed);

        if (!dimmed) {
            drawSecondHand(dc, x, y, clock.sec * Math.PI / 30);
        }
        dialInk(dc, DialStyle.BLUE, dimmed);
        dc.fillCircle(x, y, 7);
        dialInk(dc, DialStyle.STEEL, dimmed);
        dc.fillCircle(x, y, 3);
    }

    function drawSecondHand(dc, x, y, second) {
        ink(dc, DialStyle.SHADOW);
        dc.setPenWidth(4);
        radialLine(dc, x, y, second, -DialStyle.SECOND_TAIL + 5, DialStyle.SECOND_LENGTH);
        ink(dc, DialStyle.BLUE);
        dc.setPenWidth(2);
        radialLine(dc, x, y, second, -DialStyle.SECOND_TAIL + 5, DialStyle.SECOND_LENGTH);
        var tailX = x - Math.sin(second) * DialStyle.SECOND_TAIL;
        var tailY = y + Math.cos(second) * DialStyle.SECOND_TAIL;
        ink(dc, DialStyle.SHADOW);
        dc.fillCircle(tailX, tailY, 6);
        ink(dc, DialStyle.BLUE);
        dc.drawCircle(tailX, tailY, 5);
    }

    function point(x, y, sin, cos, along, across) {
        return [x + sin * along + cos * across, y - cos * along + sin * across];
    }

    function silverHand(dc, x, y, angle, length, width, dimmed) {
        var sin = Math.sin(angle);
        var cos = Math.cos(angle);
        dialInk(dc, DialStyle.SHADOW, dimmed);
        dc.fillPolygon([point(x, y, sin, cos, -15, -width - 2),
            point(x, y, sin, cos, length - 8, -width + 1), point(x, y, sin, cos, length + 2, 0),
            point(x, y, sin, cos, length - 8, width - 1), point(x, y, sin, cos, -15, width + 2)]);
        dialInk(dc, DialStyle.SILVER, dimmed);
        dc.fillPolygon([point(x, y, sin, cos, -12, -width), point(x, y, sin, cos, length - 8, 2 - width),
            point(x, y, sin, cos, length, 0), point(x, y, sin, cos, length - 8, width - 2),
            point(x, y, sin, cos, -12, width)]);
        dialInk(dc, DialStyle.STEEL, dimmed);
        dc.fillPolygon([point(x, y, sin, cos, -8, 0), point(x, y, sin, cos, length - 6, 0),
            point(x, y, sin, cos, length - 10, width - 4), point(x, y, sin, cos, -8, width - 2)]);
        dialInk(dc, DialStyle.HIGHLIGHT, dimmed);
        dc.setPenWidth(1);
        radialLine(dc, x, y, angle, 10, length - 9);
    }

    function drawAlwaysOn(dc, clock, date, indexFont, dateFont, rimX, rimY, inset, x, y) {
        blank(dc, DialStyle.BLACK);
        dc.setAntiAlias(true);
        drawIndices(dc, rimX, rimY, inset, indexFont, true);
        drawHands(dc, clock, x, y, true);
        drawDate(dc, x, y, date, dateFont, true);
    }

    function radialLine(dc, x, y, angle, inner, outer) {
        var sin = Math.sin(angle);
        var cos = Math.cos(angle);
        dc.drawLine(x + sin * inner, y - cos * inner, x + sin * outer, y - cos * outer);
    }
}

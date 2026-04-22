import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.Timer;
import Toybox.Attention;
import Toybox.System;
import Toybox.Lang;

class TimerAlarmView extends WatchUi.View {

    enum {
        STATE_SETUP,
        STATE_RUNNING
    }

    var mState            as Number = STATE_SETUP;
    var mSetMinutes       as Number = 5;
    var mSetSeconds       as Number = 0;
    var mEditField        as Number = 0;
    var mRemaining        as Number = 0;
    var mLastTick         as Number = 0;
    var mTimer            as Timer.Timer? = null;
    var mPrimedForRestart as Boolean = false;

    function initialize() {
        View.initialize();
        mSetMinutes = Settings.getLastMinutes();
        mSetSeconds = Settings.getLastSeconds();
    }

    function onLayout(dc as Graphics.Dc) as Void {
    }

    function onShow() as Void {
        WatchUi.requestUpdate();
    }

    function onHide() as Void {
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        var w  = dc.getWidth();
        var h  = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;

        if (mState == STATE_SETUP) {
            _drawSetup(dc, cx, cy, w, h);
        } else if (mState == STATE_RUNNING) {
            _drawRunning(dc, cx, cy, w, h);
        }
    }

    function _drawSetup(dc as Graphics.Dc, cx as Number, cy as Number,
                         w as Number, h as Number) as Void {
        var title = "SET TIMER";
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h / 6, Graphics.FONT_TINY, title,
                    Graphics.TEXT_JUSTIFY_CENTER);

        var minStr = mSetMinutes.format("%02d");
        var secStr = mSetSeconds.format("%02d");
        var colon  = ":";

        var bigFont = Settings.getFont();
        var fontH   = dc.getFontHeight(bigFont);
        var minW    = dc.getTextWidthInPixels(minStr, bigFont);
        var colonW  = dc.getTextWidthInPixels(colon,  bigFont);
        var secW    = dc.getTextWidthInPixels(secStr, bigFont);

        var totalW = minW + colonW + secW;
        var startX = cx - totalW / 2;
        var textY  = cy - fontH / 2;

        var minColor = (mEditField == 0) ? Graphics.COLOR_YELLOW : Graphics.COLOR_WHITE;
        var secColor = (mEditField == 1) ? Graphics.COLOR_YELLOW : Graphics.COLOR_WHITE;

        dc.setColor(minColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(startX, textY, bigFont, minStr,
                    Graphics.TEXT_JUSTIFY_LEFT);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(startX + minW, textY, bigFont, colon,
                    Graphics.TEXT_JUSTIFY_LEFT);

        dc.setColor(secColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(startX + minW + colonW, textY, bigFont, secStr,
                    Graphics.TEXT_JUSTIFY_LEFT);

        var underlineY = textY + fontH - 4;
        dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
        if (mEditField == 0) {
            dc.fillRectangle(startX, underlineY, minW, 3);
        } else {
            dc.fillRectangle(startX + minW + colonW, underlineY, secW, 3);
        }

        var hint;
        if (mPrimedForRestart) {
            hint = "START: restart";
        } else if (mEditField == 0) {
            hint = "START: set sec";
        } else {
            hint = "START: begin";
        }
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h - h / 6 - dc.getFontHeight(Graphics.FONT_XTINY),
                    Graphics.FONT_XTINY, hint,
                    Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h - h / 12 - dc.getFontHeight(Graphics.FONT_XTINY),
                    Graphics.FONT_XTINY, "UP/DOWN  +/-",
                    Graphics.TEXT_JUSTIFY_CENTER);
    }

    function _drawRunning(dc as Graphics.Dc, cx as Number, cy as Number,
                           w as Number, h as Number) as Void {
        var total = (mSetMinutes * 60 + mSetSeconds) * 1000;
        if (total <= 0) { return; }

        var elapsed  = total - mRemaining;
        var fraction = elapsed.toFloat() / total.toFloat();
        if (fraction < 0.0) { fraction = 0.0; }
        if (fraction > 1.0) { fraction = 1.0; }

        var r = (cx < cy ? cx : cy) - 6;
        dc.setPenWidth(6);
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, r);

        var sweep = (fraction * 360.0).toNumber();
        if (sweep > 0) {
            var endDeg = (90 - sweep + 360) % 360;
            dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(cx, cy, r, Graphics.ARC_CLOCKWISE, 90, endDeg);
        }
        dc.setPenWidth(1);

        var secsLeft = (mRemaining + 999) / 1000;
        var mm = secsLeft / 60;
        var ss = secsLeft % 60;
        var timeStr = mm.format("%02d") + ":" + ss.format("%02d");

        var bigFont = Settings.getFont();
        var fontH   = dc.getFontHeight(bigFont);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - fontH / 2, bigFont, timeStr,
                    Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h - h / 6 - dc.getFontHeight(Graphics.FONT_XTINY),
                    Graphics.FONT_XTINY, "BACK: cancel",
                    Graphics.TEXT_JUSTIFY_CENTER);
    }

    function adjustValue(delta as Number) as Void {
        if (mState != STATE_SETUP) { return; }
        mPrimedForRestart = false;
        if (mEditField == 0) {
            mSetMinutes += delta;
            if (mSetMinutes < 0)  { mSetMinutes = 99; }
            if (mSetMinutes > 99) { mSetMinutes = 0;  }
            Settings.setLastMinutes(mSetMinutes);
        } else {
            mSetSeconds += delta;
            if (mSetSeconds < 0)  { mSetSeconds = 59; }
            if (mSetSeconds > 59) { mSetSeconds = 0;  }
            Settings.setLastSeconds(mSetSeconds);
        }
        WatchUi.requestUpdate();
    }

    function advanceField() as Boolean {
        if (mState != STATE_SETUP) { return false; }
        if (mPrimedForRestart) {
            return startTimer();
        }
        if (mEditField == 0) {
            mEditField = 1;
            WatchUi.requestUpdate();
            return true;
        }
        return startTimer();
    }

    function backField() as Boolean {
        if (mState != STATE_SETUP) { return false; }
        mPrimedForRestart = false;
        if (mEditField == 1) {
            mEditField = 0;
            WatchUi.requestUpdate();
            return true;
        }
        return false;
    }

    function startTimer() as Boolean {
        var totalMs = (mSetMinutes * 60 + mSetSeconds) * 1000;
        if (totalMs <= 0) { return false; }
        if (Attention has :vibrate) {
            var startVibe = [
                new Attention.VibeProfile(50, 100)
            ] as Lang.Array<Attention.VibeProfile>;
            Attention.vibrate(startVibe);
        }
        mPrimedForRestart = false;
        mState     = STATE_RUNNING;
        mRemaining = totalMs;
        mLastTick  = System.getTimer();
        mTimer     = new Timer.Timer();
        mTimer.start(method(:onTick), 250, true);
        WatchUi.requestUpdate();
        return true;
    }

    function cancelTimer() as Void {
        _stopTimer();
        mPrimedForRestart = false;
        mState = STATE_SETUP;
        mEditField = 0;
        WatchUi.requestUpdate();
    }

    function onTick() as Void {
        var now     = System.getTimer();
        var elapsed = now - mLastTick;
        mLastTick   = now;
        if (mRemaining > elapsed) {
            mRemaining -= elapsed;
        } else {
            mRemaining = 0;
            _stopTimer();
            _triggerAlarm();
        }
        WatchUi.requestUpdate();
    }

    function _stopTimer() as Void {
        if (mTimer != null) {
            mTimer.stop();
            mTimer = null;
        }
    }

    function _triggerAlarm() as Void {
        if (Attention has :vibrate) {
            var ms = Settings.getVibeSec() * 1000;
            var vibeData = [
                new Attention.VibeProfile(100, ms)
            ] as Lang.Array<Attention.VibeProfile>;
            Attention.vibrate(vibeData);
        }
        mState = STATE_SETUP;
        mEditField = 0;
        mPrimedForRestart = true;
        WatchUi.requestUpdate();
    }

    function getState() as Number {
        return mState;
    }
}

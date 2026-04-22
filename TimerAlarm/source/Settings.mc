import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;

module Settings {

    const KEY_FONT_IDX     = "fontIdx";
    const KEY_VIBE_SEC     = "vibeSec";
    const KEY_LAST_MIN     = "lastMin";
    const KEY_LAST_SEC     = "lastSec";
    const DEFAULT_FONT_IDX = 2;
    const DEFAULT_VIBE_SEC = 2;
    const DEFAULT_LAST_MIN = 5;
    const DEFAULT_LAST_SEC = 0;

    function getFontIdx() as Number {
        var v = Application.Storage.getValue(KEY_FONT_IDX);
        if (v == null) { return DEFAULT_FONT_IDX; }
        var n = v as Number;
        if (n < 0) { n = 0; }
        if (n > 2) { n = 2; }
        return n;
    }

    function setFontIdx(i as Number) as Void {
        if (i < 0) { i = 0; }
        if (i > 2) { i = 2; }
        Application.Storage.setValue(KEY_FONT_IDX, i);
    }

    function getVibeSec() as Number {
        var v = Application.Storage.getValue(KEY_VIBE_SEC);
        if (v == null) { return DEFAULT_VIBE_SEC; }
        var n = v as Number;
        if (n < 1)  { n = 1;  }
        if (n > 30) { n = 30; }
        return n;
    }

    function setVibeSec(s as Number) as Void {
        if (s < 1)  { s = 1;  }
        if (s > 30) { s = 30; }
        Application.Storage.setValue(KEY_VIBE_SEC, s);
    }

    function getFont() as Graphics.FontDefinition {
        var idx = getFontIdx();
        if (idx == 0) { return Graphics.FONT_NUMBER_MEDIUM; }
        if (idx == 1) { return Graphics.FONT_NUMBER_HOT; }
        return Graphics.FONT_NUMBER_THAI_HOT;
    }

    function fontLabel(idx as Number) as String {
        if (idx == 0) { return "Small"; }
        if (idx == 1) { return "Medium"; }
        return "Large";
    }

    function vibeLabel(sec as Number) as String {
        return sec.format("%d") + " s";
    }

    function getLastMinutes() as Number {
        var v = Application.Storage.getValue(KEY_LAST_MIN);
        if (v == null) { return DEFAULT_LAST_MIN; }
        var n = v as Number;
        if (n < 0)  { n = 0;  }
        if (n > 99) { n = 99; }
        return n;
    }

    function setLastMinutes(m as Number) as Void {
        if (m < 0)  { m = 0;  }
        if (m > 99) { m = 99; }
        Application.Storage.setValue(KEY_LAST_MIN, m);
    }

    function getLastSeconds() as Number {
        var v = Application.Storage.getValue(KEY_LAST_SEC);
        if (v == null) { return DEFAULT_LAST_SEC; }
        var n = v as Number;
        if (n < 0)  { n = 0;  }
        if (n > 59) { n = 59; }
        return n;
    }

    function setLastSeconds(s as Number) as Void {
        if (s < 0)  { s = 0;  }
        if (s > 59) { s = 59; }
        Application.Storage.setValue(KEY_LAST_SEC, s);
    }
}

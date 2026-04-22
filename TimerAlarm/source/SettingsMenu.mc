import Toybox.WatchUi;
import Toybox.Lang;

module SettingsMenu {

    function build(view as TimerAlarmView) as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({ :title => "Settings" });
        menu.addItem(new WatchUi.MenuItem(
            "Font Size",
            Settings.fontLabel(Settings.getFontIdx()),
            :font,
            null
        ));
        menu.addItem(new WatchUi.MenuItem(
            "Vibration",
            Settings.vibeLabel(Settings.getVibeSec()),
            :vibe,
            null
        ));
        return menu;
    }
}

class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    var mView as TimerAlarmView;
    var mMenu as WatchUi.Menu2?;

    function initialize(view as TimerAlarmView) {
        Menu2InputDelegate.initialize();
        mView = view;
        mMenu = null;
    }

    function bindMenu(menu as WatchUi.Menu2) as Void {
        mMenu = menu;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :font) {
            var sub = _buildFontMenu();
            var del = new FontChoiceDelegate(self);
            WatchUi.pushView(sub, del, WatchUi.SLIDE_IMMEDIATE);
        } else if (id == :vibe) {
            var sub = _buildVibeMenu();
            var del = new VibeChoiceDelegate(self);
            WatchUi.pushView(sub, del, WatchUi.SLIDE_IMMEDIATE);
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        WatchUi.requestUpdate();
    }

    function refreshFontLabel() as Void {
        if (mMenu != null) {
            var idx = mMenu.findItemById(:font);
            if (idx >= 0) {
                var item = mMenu.getItem(idx) as WatchUi.MenuItem;
                item.setSubLabel(Settings.fontLabel(Settings.getFontIdx()));
                WatchUi.requestUpdate();
            }
        }
    }

    function refreshVibeLabel() as Void {
        if (mMenu != null) {
            var idx = mMenu.findItemById(:vibe);
            if (idx >= 0) {
                var item = mMenu.getItem(idx) as WatchUi.MenuItem;
                item.setSubLabel(Settings.vibeLabel(Settings.getVibeSec()));
                WatchUi.requestUpdate();
            }
        }
    }

    function _buildFontMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({ :title => "Font Size" });
        menu.addItem(new WatchUi.MenuItem("Small",  null, :f0, null));
        menu.addItem(new WatchUi.MenuItem("Medium", null, :f1, null));
        menu.addItem(new WatchUi.MenuItem("Large",  null, :f2, null));
        return menu;
    }

    function _buildVibeMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({ :title => "Vibration" });
        menu.addItem(new WatchUi.MenuItem("1 s",  null, :v1,  null));
        menu.addItem(new WatchUi.MenuItem("2 s",  null, :v2,  null));
        menu.addItem(new WatchUi.MenuItem("3 s",  null, :v3,  null));
        menu.addItem(new WatchUi.MenuItem("5 s",  null, :v5,  null));
        menu.addItem(new WatchUi.MenuItem("10 s", null, :v10, null));
        return menu;
    }
}

class FontChoiceDelegate extends WatchUi.Menu2InputDelegate {

    var mParent as SettingsMenuDelegate;

    function initialize(parent as SettingsMenuDelegate) {
        Menu2InputDelegate.initialize();
        mParent = parent;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :f0)      { Settings.setFontIdx(0); }
        else if (id == :f1) { Settings.setFontIdx(1); }
        else if (id == :f2) { Settings.setFontIdx(2); }
        mParent.refreshFontLabel();
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }
}

class VibeChoiceDelegate extends WatchUi.Menu2InputDelegate {

    var mParent as SettingsMenuDelegate;

    function initialize(parent as SettingsMenuDelegate) {
        Menu2InputDelegate.initialize();
        mParent = parent;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :v1)       { Settings.setVibeSec(1);  }
        else if (id == :v2)  { Settings.setVibeSec(2);  }
        else if (id == :v3)  { Settings.setVibeSec(3);  }
        else if (id == :v5)  { Settings.setVibeSec(5);  }
        else if (id == :v10) { Settings.setVibeSec(10); }
        mParent.refreshVibeLabel();
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }
}

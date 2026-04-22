import Toybox.WatchUi;
import Toybox.Lang;

class TimerAlarmDelegate extends WatchUi.BehaviorDelegate {

    var mView as TimerAlarmView;

    function initialize(view as TimerAlarmView) {
        BehaviorDelegate.initialize();
        mView = view;
    }

    function onPreviousPage() as Boolean {
        if (mView.getState() == TimerAlarmView.STATE_SETUP) {
            mView.adjustValue(1);
            return true;
        }
        return false;
    }

    function onNextPage() as Boolean {
        if (mView.getState() == TimerAlarmView.STATE_SETUP) {
            mView.adjustValue(-1);
            return true;
        }
        return false;
    }

    function onSelect() as Boolean {
        if (mView.getState() == TimerAlarmView.STATE_SETUP) {
            return mView.advanceField();
        }
        return false;
    }

    function onBack() as Boolean {
        var state = mView.getState();
        if (state == TimerAlarmView.STATE_RUNNING) {
            mView.cancelTimer();
            return true;
        }
        if (state == TimerAlarmView.STATE_SETUP) {
            if (mView.backField()) {
                return true;
            }
        }
        return false;
    }

    function onMenu() as Boolean {
        var menu = SettingsMenu.build(mView);
        var del  = new SettingsMenuDelegate(mView);
        del.bindMenu(menu);
        WatchUi.pushView(menu, del, WatchUi.SLIDE_IMMEDIATE);
        return true;
    }
}

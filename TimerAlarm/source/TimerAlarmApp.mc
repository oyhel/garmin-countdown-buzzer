import Toybox.Application;
import Toybox.WatchUi;
import Toybox.Lang;

class TimerAlarmApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Lang.Dictionary?) as Void {
    }

    function onStop(state as Lang.Dictionary?) as Void {
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        var view = new TimerAlarmView();
        var delegate = new TimerAlarmDelegate(view);
        return [view, delegate];
    }
}

function getApp() as TimerAlarmApp {
    return Application.getApp() as TimerAlarmApp;
}

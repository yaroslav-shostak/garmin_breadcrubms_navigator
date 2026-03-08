using Toybox.Application as App;
using Toybox.WatchUi as Ui;
using Toybox.Position;

class BreadcrumbNavigatorApp extends App.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state) {
        // Enable GPS positioning
        Position.enableLocationEvents(Position.LOCATION_CONTINUOUS, method(:onPosition));
    }

    // onStop() is called when your application is exiting
    function onStop(state) {
        Position.enableLocationEvents(Position.LOCATION_DISABLE, method(:onPosition));
    }

    // Return the initial view of your application here
    // function getInitialView() {
    //     var view = new BreadcrumbNavigatorView();
    //     var delegate = new BreadcrumbNavigatorDelegate(view);
    //     return [view, delegate];
    // }
    function getInitialView() {
        var view = new BreadcrumbNavigatorView();
        return [ view, new BreadcrumbNavigatorDelegate(view) ];
    }

    // GPS position callback
    // function onPosition(info) {
    //     var view = Ui.getActiveView();
    //     if (view != null && view has :onPositionUpdate) {
    //         view.onPositionUpdate(info);
    //     }
    // }

    // GPS position callback
    function onPosition(info as Position.Info) as Void {
        // Use WatchUi.getCurrentView() instead of getActiveView()
        // Note: It returns an array [view, delegate]
        var viewAndDelegate = Ui.getCurrentView(); 
        
        if (viewAndDelegate != null) {
            var view = viewAndDelegate[0]; // The view is the first element
            if (view has :onPositionUpdate) {
                view.onPositionUpdate(info);
            }
        }
    }

}

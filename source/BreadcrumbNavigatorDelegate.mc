using Toybox.WatchUi as Ui;

class BreadcrumbNavigatorDelegate extends Ui.BehaviorDelegate {
    
    private var _view;
    private var _lastTapTime;
    private var _longPressTimer;

    function initialize(view) {
        BehaviorDelegate.initialize();
        _view = view;
        _lastTapTime = 0;
        _longPressTimer = null;
    }

    // Handle top button press (Start/Pause)
    function onKey(keyEvent) {
        var key = keyEvent.getKey();
        
        if (key == Ui.KEY_ENTER || key == Ui.KEY_START) {
            // Top button - toggle recording
            _view.toggleRecording();
            return true;
        } else if (key == Ui.KEY_DOWN || key == Ui.KEY_LAP) {
            // Bottom button - menu or lap
            _view.showMenu();
            return true;
        }
        
        return false;
    }

    // Handle screen taps
    function onTap(clickEvent) {
        // var coords = clickEvent.getCoordinates();
        var now = System.getTimer();
        
        // Detect double tap (within 500ms)
        if (now - _lastTapTime < 500) {
            _view.resetZoom();
            _lastTapTime = 0;
        } else {
            _lastTapTime = now;
        }
        
        return true;
    }

    // Handle swipe gestures for zoom
    function onSwipe(swipeEvent) {
        var direction = swipeEvent.getDirection();
        
        if (direction == Ui.SWIPE_UP) {
            _view.zoomIn();
            return true;
        } else if (direction == Ui.SWIPE_DOWN) {
            _view.zoomOut();
            return true;
        }
        
        return false;
    }

    // Handle long press for waypoint
    function onHold(clickEvent) {
        _view.addWaypoint();
        return true;
    }
}

using Toybox.WatchUi as Ui;
using Toybox.Graphics as Gfx;
using Toybox.System;
using Toybox.Position;
using Toybox.Lang;

class BreadcrumbNavigatorView extends Ui.View {

    private var _trackManager;
    private var _projection;
    private var _navHUD;
    private var _isRecording;
    private var _zoomLevel;
    private var _screenWidth;
    private var _screenHeight;

    function initialize() {
        View.initialize();
        _trackManager = new TrackManager();
        _projection = new CoordinateProjection();
        _navHUD = new NavigationHUD();
        _isRecording = false;
        _zoomLevel = 1.0;
        
        // Venu Sq 2 dimensions
        _screenWidth = 320;
        _screenHeight = 360;
    }

    // Load your resources here
    function onLayout(dc) {
        setLayout(Rez.Layouts.MainLayout(dc));
    }

    // Called when this View is brought to the foreground
    function onShow() {
    }

    // Update the view
    function onUpdate(dc) {
        // Clear screen with black background (AMOLED optimization)
        dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_BLACK);
        dc.clear();
        
        // Draw the breadcrumb trail
        drawTrack(dc);
        
        // Draw waypoints
        drawWaypoints(dc);
        
        // Draw navigation HUD
        _navHUD.draw(dc, _trackManager, _screenWidth, _screenHeight);
        
        // Draw status indicator
        drawStatusIndicator(dc);
    }

    // Called when this View is removed from the screen
    function onHide() {
    }

    // GPS position update callback
    function onPositionUpdate(info) {
        if (info.accuracy >= Position.QUALITY_POOR && _isRecording) {
            var lat = info.position.toDegrees()[0];
            var lon = info.position.toDegrees()[1];
            var heading = info.heading;
            
            _trackManager.addPoint(lat, lon, heading);
            _navHUD.updatePosition(lat, lon, heading, info.accuracy);
            
            Ui.requestUpdate();
        }
    }

    // Toggle recording state
    function toggleRecording() {
        _isRecording = !_isRecording;
        
        if (_isRecording && _trackManager.getPointCount() == 0) {
            // First point - set as start
            _trackManager.markStart();
        }
        
        Ui.requestUpdate();
    }

    // Add waypoint at current position
    function addWaypoint() {
        if (_trackManager.getCurrentPosition() != null) {
            _trackManager.addWaypoint();
            Ui.requestUpdate();
        }
    }

    // Zoom controls
    function zoomIn() {
        _zoomLevel = _zoomLevel * 1.25;
        if (_zoomLevel > 5.0) {
            _zoomLevel = 5.0;
        }
        Ui.requestUpdate();
    }

    function zoomOut() {
        _zoomLevel = _zoomLevel / 1.25;
        if (_zoomLevel < 0.2) {
            _zoomLevel = 0.2;
        }
        Ui.requestUpdate();
    }

    function resetZoom() {
        _zoomLevel = 1.0;
        Ui.requestUpdate();
    }

    // Show menu
    function showMenu() {
        // Simple menu toggle - could expand to full menu
        // For now, just add a lap marker
        if (_isRecording) {
            _trackManager.addLap();
            Ui.requestUpdate();
        }
    }

    // Draw the breadcrumb track
    private function drawTrack(dc) {
        var points = _trackManager.getPoints();
        
        if (points.size() < 2) {
            return;
        }
        
        // Calculate bounds for auto-fit
        var bounds = _trackManager.getBounds();
        if (bounds == null) {
            return;
        }
        
        // Set up projection
        _projection.setup(bounds, _screenWidth, _screenHeight, _zoomLevel);
        
        // Draw track as green line
        dc.setColor(Gfx.COLOR_GREEN, Gfx.COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        
        for (var i = 0; i < points.size() - 1; i++) {
            var p1 = _projection.project(points[i][0], points[i][1]);
            var p2 = _projection.project(points[i + 1][0], points[i + 1][1]);
            
            if (p1 != null && p2 != null) {
                dc.drawLine(p1[0], p1[1], p2[0], p2[1]);
            }
        }
        
        // Draw start point as red square
        if (points.size() > 0) {
            var start = _projection.project(points[0][0], points[0][1]);
            if (start != null) {
                dc.setColor(Gfx.COLOR_RED, Gfx.COLOR_TRANSPARENT);
                dc.fillRectangle(start[0] - 4, start[1] - 4, 8, 8);
            }
        }
        
        // Draw current position as blue triangle
        if (points.size() > 0) {
            var current = _projection.project(points[points.size() - 1][0], points[points.size() - 1][1]);
            if (current != null) {
                dc.setColor(Gfx.COLOR_BLUE, Gfx.COLOR_TRANSPARENT);
                drawTriangle(dc, current[0], current[1], 6);
            }
        }
    }

    // Draw waypoints
    private function drawWaypoints(dc) {
        var waypoints = _trackManager.getWaypoints();
        
        dc.setColor(Gfx.COLOR_YELLOW, Gfx.COLOR_TRANSPARENT);
        
        for (var i = 0; i < waypoints.size(); i++) {
            var wp = _projection.project(waypoints[i][0], waypoints[i][1]);
            if (wp != null) {
                dc.fillCircle(wp[0], wp[1], 5);
            }
        }
    }

    // Draw status indicator
    private function drawStatusIndicator(dc) {
        var statusText = _isRecording ? Ui.loadResource(Rez.Strings.Tracking) : Ui.loadResource(Rez.Strings.Paused);
        
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
        dc.drawText(_screenWidth / 2, 10, Gfx.FONT_TINY, statusText, Gfx.TEXT_JUSTIFY_CENTER);
    }

    // Helper function to draw a triangle (for current position marker)
    private function drawTriangle(dc, x, y, size) {
        var points = [
            [x, y - size],
            [x - size, y + size],
            [x + size, y + size]
        ];
        dc.fillPolygon(points);
    }
}

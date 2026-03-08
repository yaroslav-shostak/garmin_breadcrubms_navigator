using Toybox.Graphics as Gfx;
using Toybox.WatchUi as Ui;
using Toybox.System;
using Toybox.Math;

class NavigationHUD {
    
    private var _currentLat;
    private var _currentLon;
    private var _currentHeading;
    private var _gpsQuality;

    function initialize() {
        _currentLat = null;
        _currentLon = null;
        _currentHeading = 0;
        _gpsQuality = 0;
    }

    // Update position data
    function updatePosition(lat, lon, heading, quality) {
        _currentLat = lat;
        _currentLon = lon;
        _currentHeading = heading;
        _gpsQuality = quality;
    }

    // Draw the HUD overlay
    function draw(dc, trackManager, screenWidth, screenHeight) {
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
        
        // Draw distance to start (top center, below status)
        drawDistanceToStart(dc, trackManager, screenWidth);
        
        // Draw coordinates (bottom)
        drawCoordinates(dc, screenHeight);
        
        // Draw compass arrow (top right)
        drawCompass(dc, trackManager, screenWidth);
        
        // Draw GPS and battery status (top left)
        drawStatus(dc);
    }

    // Draw distance to start
    private function drawDistanceToStart(dc, trackManager, screenWidth) {
        var distance = trackManager.getDistanceToStart();
        var distanceText;
        
        if (distance < 1000) {
            distanceText = distance.format("%d") + " m";
        } else {
            distanceText = (distance / 1000.0).format("%.2f") + " km";
        }
        
        var label = Ui.loadResource(Rez.Strings.Distance) + " " + Ui.loadResource(Rez.Strings.ToStart);
        
        dc.setColor(Gfx.COLOR_LT_GRAY, Gfx.COLOR_TRANSPARENT);
        dc.drawText(screenWidth / 2, 30, Gfx.FONT_TINY, label, Gfx.TEXT_JUSTIFY_CENTER);
        
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
        dc.drawText(screenWidth / 2, 45, Gfx.FONT_NUMBER_MEDIUM, distanceText, Gfx.TEXT_JUSTIFY_CENTER);
    }

    // Draw current coordinates
    private function drawCoordinates(dc, screenHeight) {
        if (_currentLat == null || _currentLon == null) {
            return;
        }
        
        var latText = _currentLat.format("%.5f");
        var lonText = _currentLon.format("%.5f");
        var coordText = latText + ", " + lonText;
        
        dc.setColor(Gfx.COLOR_LT_GRAY, Gfx.COLOR_TRANSPARENT);
        dc.drawText(160, screenHeight - 30, Gfx.FONT_XTINY, coordText, Gfx.TEXT_JUSTIFY_CENTER);
    }

    // Draw compass arrow
    private function drawCompass(dc, trackManager, screenWidth) {
        var startPoint = trackManager.getStartPoint();
        
        if (startPoint == null || _currentLat == null) {
            return;
        }
        
        // Calculate bearing to start
        var bearing = calculateBearing(_currentLat, _currentLon, startPoint[0], startPoint[1]);
        
        // Adjust for current heading
        var relativeAngle = bearing - _currentHeading;
        
        // Draw arrow pointing to start
        var centerX = screenWidth - 30;
        var centerY = 90;
        var arrowLength = 15;
        
        dc.setColor(Gfx.COLOR_RED, Gfx.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        
        // Calculate arrow end point
        var angleRad = Math.toRadians(relativeAngle);
        var endX = centerX + (arrowLength * Math.sin(angleRad));
        var endY = centerY - (arrowLength * Math.cos(angleRad));
        
        // Draw arrow line
        dc.drawLine(centerX, centerY, endX, endY);
        
        // Draw arrowhead
        var arrowHeadSize = 5;
        var leftAngle = angleRad - Math.toRadians(150);
        var rightAngle = angleRad + Math.toRadians(150);
        
        var leftX = endX + (arrowHeadSize * Math.sin(leftAngle));
        var leftY = endY - (arrowHeadSize * Math.cos(leftAngle));
        var rightX = endX + (arrowHeadSize * Math.sin(rightAngle));
        var rightY = endY - (arrowHeadSize * Math.cos(rightAngle));
        
        dc.drawLine(endX, endY, leftX, leftY);
        dc.drawLine(endX, endY, rightX, rightY);
        
        // Draw compass circle
        dc.setColor(Gfx.COLOR_DK_GRAY, Gfx.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawCircle(centerX, centerY, 20);
    }

    // Draw GPS and battery status
    private function drawStatus(dc) {
        var stats = System.getSystemStats();
        var battery = stats.battery;
        
        // GPS indicator
        var gpsText = "GPS";
        var gpsColor;
        
        if (_gpsQuality >= 3) {
            gpsColor = Gfx.COLOR_GREEN;
        } else if (_gpsQuality >= 2) {
            gpsColor = Gfx.COLOR_YELLOW;
        } else {
            gpsColor = Gfx.COLOR_RED;
        }
        
        dc.setColor(gpsColor, Gfx.COLOR_TRANSPARENT);
        dc.drawText(10, 80, Gfx.FONT_XTINY, gpsText, Gfx.TEXT_JUSTIFY_LEFT);
        
        // Battery indicator
        var batteryText = battery.format("%d") + "%";
        var batteryColor;
        
        if (battery > 20) {
            batteryColor = Gfx.COLOR_WHITE;
        } else if (battery > 10) {
            batteryColor = Gfx.COLOR_YELLOW;
        } else {
            batteryColor = Gfx.COLOR_RED;
        }
        
        dc.setColor(batteryColor, Gfx.COLOR_TRANSPARENT);
        dc.drawText(10, 95, Gfx.FONT_XTINY, batteryText, Gfx.TEXT_JUSTIFY_LEFT);
    }

    // Calculate bearing between two points
    private function calculateBearing(lat1, lon1, lat2, lon2) {
        var dLon = Math.toRadians(lon2 - lon1);
        var lat1Rad = Math.toRadians(lat1);
        var lat2Rad = Math.toRadians(lat2);
        
        var y = Math.sin(dLon) * Math.cos(lat2Rad);
        var x = Math.cos(lat1Rad) * Math.sin(lat2Rad) -
                Math.sin(lat1Rad) * Math.cos(lat2Rad) * Math.cos(dLon);
        
        var bearing = Math.toDegrees(Math.atan2(y, x));
        
        // Normalize to 0-360
        bearing = ((bearing + 360).toNumber()) % 360;
        
        return bearing;
    }
}

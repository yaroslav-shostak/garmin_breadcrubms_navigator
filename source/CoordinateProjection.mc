using Toybox.Math;
using Toybox.Lang;

class CoordinateProjection {
    
    private var _centerLat;
    private var _centerLon;
    private var _scale;
    private var _offsetX;
    private var _offsetY;
    private var _screenWidth;
    private var _screenHeight;

    function initialize() {
        _centerLat = 0;
        _centerLon = 0;
        _scale = 1.0;
        _offsetX = 0;
        _offsetY = 0;
        _screenWidth = 320;
        _screenHeight = 360;
    }

    // Set up projection based on track bounds
    function setup(bounds, screenWidth, screenHeight, zoomLevel) {
        _screenWidth = screenWidth;
        _screenHeight = screenHeight;
        
        // Calculate center of bounds
        _centerLat = (bounds[:minLat] + bounds[:maxLat]) / 2;
        _centerLon = (bounds[:minLon] + bounds[:maxLon]) / 2;
        
        // Calculate scale to fit all points on screen
        var latRange = bounds[:maxLat] - bounds[:minLat];
        var lonRange = bounds[:maxLon] - bounds[:minLon];
        
        // Add padding (10% margin)
        latRange = latRange * 1.1;
        lonRange = lonRange * 1.1;
        
        // Avoid division by zero
        if (latRange < 0.0001) { latRange = 0.0001; }
        if (lonRange < 0.0001) { lonRange = 0.0001; }
        
        // Calculate scale factors for both dimensions
        var scaleX = screenWidth / (lonRange * 111320.0 * Math.cos(Math.toRadians(_centerLat)));
        var scaleY = screenHeight / (latRange * 111320.0);
        
        // Use the smaller scale to ensure everything fits
        _scale = (scaleX < scaleY) ? scaleX : scaleY;
        
        // Apply user zoom level
        _scale = _scale * zoomLevel;
        
        // Calculate offsets to center the map
        _offsetX = screenWidth / 2;
        _offsetY = screenHeight / 2;
    }

    // Project lat/lon to screen coordinates
    function project(lat, lon) {
        // Convert to meters from center point
        var x = (lon - _centerLon) * 111320.0 * Math.cos(Math.toRadians(_centerLat));
        var y = (lat - _centerLat) * 111320.0;
        
        // Apply scale and offset
        var screenX = (x * _scale) + _offsetX;
        var screenY = _offsetY - (y * _scale); // Invert Y axis
        
        // Check if point is on screen
        if (screenX < -100 || screenX > _screenWidth + 100 || 
            screenY < -100 || screenY > _screenHeight + 100) {
            return null; // Off screen
        }
        
        return [screenX.toNumber(), screenY.toNumber()];
    }
}

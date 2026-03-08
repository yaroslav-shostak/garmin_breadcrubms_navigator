using Toybox.Lang;
using Toybox.Math;

class TrackManager {
    
    private var _points;          // Array of [lat, lon, heading]
    private var _waypoints;       // Array of [lat, lon, name]
    private var _laps;            // Array of lap indices
    private var _startPoint;      // [lat, lon]
    private var _currentLat;
    private var _currentLon;
    private var _currentHeading;
    private var _lastHeading;
    private var _totalDistance;
    private var _maxPoints;

    function initialize() {
        _points = [];
        _waypoints = [];
        _laps = [];
        _startPoint = null;
        _currentLat = null;
        _currentLon = null;
        _currentHeading = 0;
        _lastHeading = 0;
        _totalDistance = 0;
        _maxPoints = 1000;
    }

    // Add a GPS point to the track
    function addPoint(lat, lon, heading) {
        _currentLat = lat;
        _currentLon = lon;
        
        if (heading != null) {
            _currentHeading = heading;
        }
        
        // Check if direction changed significantly (>10 degrees)
        var shouldAdd = false;
        
        if (_points.size() == 0) {
            shouldAdd = true;
        } else {
            // Check heading change
            // var headingDiff = Toybox.Math.abs(heading - _lastHeading);
            var diff = heading - _lastHeading;
            var headingDiff = (diff < 0) ? -diff : diff;
            
            if (headingDiff > 10 || headingDiff < -10) {
                shouldAdd = true;
            }
            
            // Or add every 5 seconds (handled by GPS callback rate)
            // For now, we'll add conservatively based on heading
            if (_points.size() % 3 == 0) {
                shouldAdd = true;
            }
        }
        
        if (shouldAdd) {
            _points.add([lat, lon, heading]);
            _lastHeading = heading;
            
            // Simplify if too many points
            if (_points.size() > _maxPoints) {
                simplifyTrack();
            }
            
            // Update distance
            if (_points.size() > 1) {
                var prev = _points[_points.size() - 2];
                _totalDistance += haversineDistance(prev[0], prev[1], lat, lon);
            }
        }
    }

    // Mark the starting point
    function markStart() {
        if (_currentLat != null && _currentLon != null) {
            _startPoint = [_currentLat, _currentLon];
        }
    }

    // Add a waypoint
    function addWaypoint() {
        if (_currentLat != null && _currentLon != null) {
            _waypoints.add([_currentLat, _currentLon, "WP" + (_waypoints.size() + 1)]);
        }
    }

    // Add a lap marker
    function addLap() {
        _laps.add(_points.size());
    }

    // Get all track points
    function getPoints() {
        return _points;
    }

    // Get all waypoints
    function getWaypoints() {
        return _waypoints;
    }

    // Get point count
    function getPointCount() {
        return _points.size();
    }

    // Get current position
    function getCurrentPosition() {
        if (_currentLat != null && _currentLon != null) {
            return [_currentLat, _currentLon];
        }
        return null;
    }

    // Get start point
    function getStartPoint() {
        return _startPoint;
    }

    // Get current heading
    function getCurrentHeading() {
        return _currentHeading;
    }

    // Get distance to start
    function getDistanceToStart() {
        if (_startPoint == null || _currentLat == null) {
            return 0;
        }
        return haversineDistance(_startPoint[0], _startPoint[1], _currentLat, _currentLon);
    }

    // Get total distance traveled
    function getTotalDistance() {
        return _totalDistance;
    }

    // Get bounds of the track for auto-zoom
    function getBounds() {
        if (_points.size() == 0) {
            return null;
        }
        
        var minLat = _points[0][0];
        var maxLat = _points[0][0];
        var minLon = _points[0][1];
        var maxLon = _points[0][1];
        
        for (var i = 1; i < _points.size(); i++) {
            if (_points[i][0] < minLat) { minLat = _points[i][0]; }
            if (_points[i][0] > maxLat) { maxLat = _points[i][0]; }
            if (_points[i][1] < minLon) { minLon = _points[i][1]; }
            if (_points[i][1] > maxLon) { maxLon = _points[i][1]; }
        }
        
        return {
            :minLat => minLat,
            :maxLat => maxLat,
            :minLon => minLon,
            :maxLon => maxLon
        };
    }

    // Haversine distance formula (returns meters)
    function haversineDistance(lat1, lon1, lat2, lon2) {
        var R = 6371000; // Earth radius in meters
        var dLat = Math.toRadians(lat2 - lat1);
        var dLon = Math.toRadians(lon2 - lon1);
        
        var a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
                Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2)) *
                Math.sin(dLon / 2) * Math.sin(dLon / 2);
        
        var c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        
        return R * c;
    }

    // Simplified Ramer-Douglas-Peucker algorithm
    private function simplifyTrack() {
        // Simple approach: remove every other point
        // A full RDP implementation would be more sophisticated
        var simplified = [];
        
        for (var i = 0; i < _points.size(); i += 2) {
            simplified.add(_points[i]);
        }
        
        // Always keep the last point
        if (_points.size() % 2 == 0) {
            simplified.add(_points[_points.size() - 1]);
        }
        
        _points = simplified;
    }
}

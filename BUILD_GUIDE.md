# Breadcrumb Navigator - Build & Test Guide

## Prerequisites

1. **Garmin Connect IQ SDK**
   - Download: https://developer.garmin.com/connect-iq/sdk/
   - Install Visual Studio Code
   - Add Monkey C extension from VS Code marketplace

2. **Developer Key**
   - Sign up at: https://developer.garmin.com/
   - Generate a developer key (`.der` file)
   - Save it securely

3. **Launcher Icon** (Required)
   - Create an 80×80 pixel PNG image
   - Design: Black background with neon green breadcrumb trail
   - Save to: `resources/drawables/launcher_icon.png`

## Quick Start

### Using VS Code (Recommended)

1. Open the project folder in VS Code:
   ```bash
   code /var/www/else/garmin/breadcrumb_navigator
   ```

2. Set your developer key:
   - Open Command Palette (Ctrl+Shift+P)
   - Run: "Monkey C: Edit Application"
   - Configure developer key path

3. Build:
   - Press F5 or
   - Command Palette → "Monkey C: Build for Device"
   - Select "Venu Sq 2"

4. Run in simulator:
   - Simulator should auto-launch
   - Load a GPS route: Simulation → FIT File
   - Start the simulation

### Using Command Line

```bash
cd /var/www/else/garmin/breadcrumb_navigator

# Build
monkeyc -o breadcrumb.prg \
        -f monkey.jungle \
        -y /path/to/your/developer_key.der \
        -d venusq2

# Launch simulator
connectiq &

# Then load breadcrumb.prg through the simulator GUI
```

## Testing the App

### In Simulator

1. **Load the app** in Venu Sq 2 simulator
2. **Simulate GPS route**:
   - Simulation → Load FIT/GPX file
   - Or: Create custom route with waypoints
3. **Test features**:
   - Press top button to start recording
   - Watch green breadcrumb path draw in real-time
   - Swipe up/down to zoom
   - Double-tap to reset zoom
   - Long press to add waypoint
   - Check HUD displays distance, coordinates, compass

### On Physical Device (Optional)

1. Connect Garmin Venu Sq 2 to computer
2. Open Garmin Express
3. Enable developer mode
4. Sideload `breadcrumb.prg`
5. Go outdoors and test real GPS tracking

## Troubleshooting

### Build Errors

**"Cannot find resource Rez.Strings.AppName"**
- Ensure `resources/strings/strings.xml` exists
- Verify string IDs match code references

**"Invalid developer key"**
- Regenerate key from developer portal
- Check file path in build command

### Runtime Issues

**Black screen**
- Check if layout loads correctly
- Verify Graphics API calls

**No GPS data**
- In simulator: Load a FIT/GPX file first
- On device: Go outdoors for GPS signal

**App crashes**
- Check memory usage in simulator
- Reduce max points if needed (edit `TrackManager.mc`, line with `_maxPoints`)

## Project Summary

**Files Created:** 12 source files + resources
**Languages:** MonkeyC, XML
**Target Device:** Garmin Venu Sq 2 (320×360 AMOLED)
**Min API:** Connect IQ 4.0.0

**Core Features:**
- ✅ Real-time GPS breadcrumb trail
- ✅ Navigation HUD (distance, coordinates, compass)
- ✅ Waypoint markers
- ✅ Auto & manual zoom
- ✅ AMOLED-optimized (black background)
- ✅ Bilingual (🇺🇦 Ukrainian / 🇬🇧 English)

## Need Help?

- **Connect IQ Documentation**: https://developer.garmin.com/connect-iq/
- **API Reference**: https://developer.garmin.com/connect-iq/api-docs/
- **Forums**: https://forums.garmin.com/developer/connect-iq/

Happy navigating! 🗺️✨

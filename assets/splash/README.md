# Splash Screen Themes

This directory contains two different splash screen themes for the app.

## Available Themes

### Theme 1: Dark with Blue Accent
- **File**: `splash_theme1.yaml`
- **Background**: Dark (#1a1a1a)
- **Accent**: Blue (#2196F3)
- **Style**: Clean dark theme with blue accent color

### Theme 2: Dark with Gradient
- **File**: `splash_theme2.yaml`
- **Background**: Dark (#0d1117)
- **Accent**: Dark gray (#161b22)
- **Style**: Dark theme with gradient-like effect

## How to Use

1. **Generate all themes**:
   ```bash
   dart run generate_splash.dart
   ```

2. **Generate specific theme**:
   ```bash
   # Theme 1 (Dark with blue accent)
   dart run flutter_native_splash:create --path=assets/splash/splash_theme1.yaml
   
   # Theme 2 (Dark with gradient)
   dart run flutter_native_splash:create --path=assets/splash/splash_theme2.yaml
   ```

3. **Switch themes**:
   - Copy the desired theme configuration from the YAML files
   - Paste it into your `pubspec.yaml` file
   - Run `flutter pub get`

## Theme Configuration

Both themes include:
- ✅ Android support
- ✅ iOS support
- ✅ Dark mode support
- ✅ Full screen mode
- ✅ Logo centered
- ✅ Custom background colors

## Colors Used

### Theme 1 (Blue Accent)
- Background: `#1a1a1a`
- Icon background: `#2196F3`
- Dark mode background: `#0d1117`
- Dark mode icon background: `#1976D2`

### Theme 2 (Gradient)
- Background: `#0d1117`
- Icon background: `#161b22`
- Dark mode background: `#000000`
- Dark mode icon background: `#21262d`

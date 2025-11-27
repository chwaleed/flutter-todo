# App Icon Update Guide

## Overview

This guide will help you update the app icon for the Todo App across all platforms.

## Quick Method (Recommended)

### Using flutter_launcher_icons package

1. **Add the package to pubspec.yaml**:

```yaml
dev_dependencies:
  flutter_launcher_icons: ^0.13.1
```

2. **Add icon configuration to pubspec.yaml**:

```yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/icon/app_icon.png"
  adaptive_icon_background: "#6366F1"
  adaptive_icon_foreground: "assets/icon/app_icon_foreground.png"
```

3. **Create your icon**:

   - Create a folder: `assets/icon/`
   - Add your app icon as `app_icon.png` (1024x1024 px recommended)
   - For Android adaptive icon, also create `app_icon_foreground.png`

4. **Generate icons**:

```bash
flutter pub get
flutter pub run flutter_launcher_icons
```

## Manual Method

### Android

1. Navigate to `android/app/src/main/res/`
2. Replace icons in these folders:
   - `mipmap-hdpi/ic_launcher.png` (72x72)
   - `mipmap-mdpi/ic_launcher.png` (48x48)
   - `mipmap-xhdpi/ic_launcher.png` (96x96)
   - `mipmap-xxhdpi/ic_launcher.png` (144x144)
   - `mipmap-xxxhdpi/ic_launcher.png` (192x192)

### iOS

1. Navigate to `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
2. Replace all icon files according to the sizes specified in `Contents.json`
3. Required sizes:
   - 20x20, 29x29, 40x40, 60x60, 76x76, 83.5x83.5, 1024x1024
   - Each at @1x, @2x, and @3x scales

### macOS

1. Navigate to `macos/Runner/Assets.xcassets/AppIcon.appiconset/`
2. Replace icon files with appropriate sizes

### Web

1. Navigate to `web/icons/`
2. Replace:
   - `Icon-192.png`
   - `Icon-512.png`
   - `Icon-maskable-192.png`
   - `Icon-maskable-512.png`
3. Also replace `web/favicon.png`

## Icon Design Tips

### Modern Todo App Icon Ideas:

1. **Checkmark in Circle**: Simple, recognizable
2. **List with Checkboxes**: Clearly represents tasks
3. **Calendar with Check**: Combines scheduling and completion
4. **Minimalist Checkbox**: Clean, modern look

### Design Guidelines:

- Use the app's primary color: `#6366F1` (indigo)
- Keep it simple and recognizable at small sizes
- Avoid text in the icon
- Use a consistent style across all platforms
- Test visibility on both light and dark backgrounds

### Recommended Tools:

- **Figma** (free, web-based)
- **Canva** (free templates available)
- **Adobe Illustrator** (professional)
- **Inkscape** (free, open-source)

### Online Icon Generators:

- https://icon.kitchen/ (Free, easy to use)
- https://www.appicon.co/ (Generates all sizes)
- https://makeappicon.com/ (Comprehensive)

## Color Scheme

Use these colors from the app theme:

- Primary: `#6366F1` (Indigo)
- Secondary: `#8B5CF6` (Purple)
- Accent: `#06B6D4` (Cyan)
- Background: White or `#FAFAFA`

## Testing

After updating icons:

1. Clean build: `flutter clean`
2. Rebuild: `flutter pub get`
3. Run on device: `flutter run`
4. Check icon appears correctly on home screen
5. Test on both light and dark system themes

## Notes

- Icons may take a few seconds to update on device after installation
- On iOS, you may need to uninstall and reinstall the app
- On Android, clearing app data may help refresh the icon

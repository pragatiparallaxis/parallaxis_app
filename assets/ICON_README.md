Icon replacement instructions
===========================

Drop-in icon set instructions for replacing the Mattermost icons with a custom Parallaxis icon.

Required layout for the source folder you will pass to `scripts/update_app_icons.sh`:

- android/
  - mipmap-mdpi/
    - ic_launcher.png
    - ic_launcher_foreground.png (optional)
    - ic_notification.png (optional)
  - mipmap-hdpi/
  - mipmap-xhdpi/
  - mipmap-xxhdpi/
  - mipmap-xxxhdpi/
  - mipmap-anydpi-v26/
    - ic_launcher.xml
    - ic_launcher_round.xml

- ios/
  - (all PNG files that correspond to the files currently in `ios/Mattermost/Images.xcassets/AppIcon.appiconset`)

Example usage (from project root):

  ./scripts/update_app_icons.sh /path/to/parallaxis-icons

Notes:
- The script will copy files into `android/app/src/main/res/<mipmap-*>` and `ios/Mattermost/Images.xcassets/AppIcon.appiconset`.
- After running the script, rebuild the Android app (`npm run android`) or run the iOS simulator build. iOS may require a successful `pod install` beforehand.
- If you want me to copy and install a Parallaxis icon set, upload the icon files (or give me a path) and I can run the script and then rebuild Android to verify.

# TWISTED METAL: RE-TWIZT — Godot Android Project

**Native game project. Not HTML. Not a website.**

This is a small 3D arcade arena prototype made in Godot 4.8 using GDScript.
It creates the arena, placeholder cars, three simple rival drivers, a follow camera,
health display, and touchscreen controls at runtime.

## Build directly on Android (no PC)

1. Install **Godot Engine for Android** from the official Godot Android download page / Google Play.
2. Install **GABE (Godot Android Build Environment)**, the official companion app.
3. Extract this ZIP into a folder on your phone, such as Documents/GodotProjects/RE-TWIZT.
4. Open Godot Android Editor and import `project.godot` from that folder.
5. Open the project and press Run to test it inside the editor.
6. Configure an Android export preset in Project → Export.
7. Use the Android export option. If you choose Gradle/custom export, GABE handles the build dependencies.
8. Export an APK, then install it on your device.

The official Godot announcement says GABE enables APK and AAB builds on Android devices:
https://godotengine.org/article/gabe-stable-release/

## Touch controls
- Left virtual stick: steer
- ACCEL: accelerate
- REVERSE: reverse
- BOOST: boost
- HANDBRAKE: handbrake
- FIRE: launch a fictional arcade energy orb
- RESTART: restart the arena

Keyboard controls are also available when testing:
- W / Up: accelerate
- S / Down: reverse
- A / D or arrows: steer
- Shift: boost
- Ctrl / Space: fire

## Notes and limitations
- This is an early playable-style prototype scaffold, not a finished commercial game.
- Cars and arena use simple 3D placeholder shapes.
- Rival driving is basic prototype AI.
- The project has not been run or validated in the Godot editor in this environment.
- If the editor reports script errors, send a screenshot of the first error and I can help fix it.
- Use the Compatibility renderer for broad Android device support. Lower 3D resolution / graphics settings if performance is slow.
- This is a fan-inspired, non-official project and is not affiliated with the Twisted Metal rights holders.

## Optional: cloud APK build
A best-effort GitHub Actions workflow and phone-friendly setup notes are included in
CLOUD_BUILD_GUIDE.txt. This does not mean an APK is already built. You must upload the
project contents (including the hidden .github folder) to GitHub and run the workflow.
The first build may fail if the CI container's Android export tools/templates differ;
share the first error log for troubleshooting.

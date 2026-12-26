# Rise of Dynasties : Conquest

Binary Builds · Prototype 0.0.1 · Godot 4.7.2 stable · GDScript

An offline Android feasibility build with an original 3D skirmish. The export uses Compatibility as a provisional baseline. The Android Mobile renderer comparison and physical performance gate remain open. The APK is a debug build for arm64-v8a, package `com.binarybuilds.conquest.prototype`. The prototype art is generated from geometry at startup. It does not represent the intended realistic production materials or animation cost.

## Play a short match

1. You control teal. Four workers automatically collect food, wood, stone and gold. Drag to pan. Pinch or scroll to zoom. Tap the minimap to jump.
2. A worker starts selected. Tap **Barracks**, tap open land a little south of your keep, then **Build**. Choose another site if you see a red outline. Construction is timed in this version and does not occupy the worker.
3. Tap the completed barracks and train militia or archers. One production slot is available per building. Tap **Keep** to train workers. Select a worker and tap a resource marker to gather. Build houses to increase your population cap.
4. Tap **Army** to select all fighters. Tap terrain to move, an enemy to attack, or **Assault** to attack the opposing keep. A group of militia arriving together has a better chance than lone units. The rival begins its main attack around 2 minutes 20 seconds.
5. **Pause** freezes time and queues orders. **Menu** suspends play and offers resume, surrender, a new match or benchmark. New skirmish and benchmark discard the current match. This prototype has no disk saves.

Destroy the red keep to win. This short test map has open visibility, a single bridge, and a scripted opponent. The rival uses the same costs and production rules but knows the starting locations. Workers gather until reassigned or the node runs out. Scenery is decorative. Units can overlap and do not yet use coordinated formations. There is no audio, formal tutorial, research or faction progression.

## Reproduce the build

Import project.godot in Godot 4.7.2 stable with matching templates. Commands below run from this directory. No add-ons or paid services are needed.

```sh
godot --headless --editor --quit
godot --headless --script tests/run.gd
godot --headless --script tests/controls.gd
godot
```

Configure Android SDK, platform tools, Android build tools and Java in Godot Editor Settings using the [Godot Android export guide](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html). The cloud export used OpenJDK 21 and Android build tools 35.0.0, with the stock Godot APK template targeting API 36. Use a locally generated debug key. Keys and editor settings are excluded. APK updates require the same signing key or an uninstall that deletes local data.

```sh
mkdir -p build/web
touch build/.gdignore
godot --headless --export-debug Android build/Conquest.apk
apksigner verify --verbose build/Conquest.apk
aapt dump permissions build/Conquest.apk
godot --headless --export-debug Web build/web/index.html
```

For the optional browser build use an HTTP server with WebAssembly MIME support. It requires WebGL 2. No web server is necessary for the Android version.

## Device gate

- Install the APK on an arm64 Android device. Record model, RAM, OS, renderer, build ID and battery level. Disable networking and cold launch. Check time to control, touch targets, cutouts, background/resume, win/loss and restart.
- Choose **Menu → Run benchmark**. It sweeps the same scene with 100 moving troops and 30 structures across 128 × 128 cells. Motion follows a script without real pathfinding or combat. Allow two seconds of warmup and ten minutes of measured frames. Do not interact or background the app during the run.
- Record the result shown in the menu. Aim for sustained 30 FPS and p95 ≤40 ms. With USB debugging on this debug build, use `adb shell dumpsys meminfo com.binarybuilds.conquest.prototype` for PSS. The app writes sorted frame intervals and device details to `user://benchmark.json`. Copy the report before repeating. Run the same route with a Mobile renderer build on a compatible Vulkan device. Repeat the longer 30-minute thermal and battery test with real gameplay.
- Desktop shortcut `godot -- --benchmark --quick` measures about three seconds after warmup. This checks the instrumentation only. To capture a frame use `godot -- --capture` with a graphical display.

## Files and licensing

- scripts/match.gd holds the fixed-tick simulation, ledger, navigation, AI and orders. scripts/main.gd handles session, camera, input and presentation. scripts/art.gd builds the meshes. scripts/hud.gd draws the touch interface.
- docs/ contains the supplied specification, roadmap, implementation tracker and test notes. tests/ contains dependency-free Godot checks.
- The icon, HUD shapes and procedural models were created for this project. No third-party model, music or texture packs are included. The runtime uses the Godot default font. [Godot Engine license and third-party notices](https://godotengine.org/license/) apply. Before distribution include applicable engine and dependency notices in game credits.

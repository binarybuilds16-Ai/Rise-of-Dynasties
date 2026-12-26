# Prototype 0.0.1 verification

The source project runs in Godot 4.7.2 stable on Linux. Automated checks use a fresh in-memory game. The two headless scripts cover transactions, placement, ownership, queued spending, worker delivery, completion, win and loss scenarios, benchmark counts, touch controls and restart. See tests/ for assertions. They do not certify the corresponding full manual PRD cases.

Two desktop renders were inspected at 1280×720 and 1600×720. The short benchmark under Mesa llvmpipe (CPU software rendering, Compatibility, 1280×720) returned 5.2 FPS and 205.3 ms p95 for 3.1 s. This environment has no Android GPU measurement. See desktop-smoke.json for samples. No conclusion about phone performance or the renderer choice follows from this run.

The debug test package uses a temporary ID and a local debug key. Physical install, airplane-mode cold launch, gestures on a phone, 10-minute device timing, memory sampling, Mobile comparison and long-session thermal tests remain open. No store upload or permanent package reservation has occurred.

Next engineering priorities are bounded route recovery and troop spacing in crowded encounters, true worker-driven building progress, save-state fixtures, and profiling with representative textured models on the target phone.

# Rise of Dynasties : Conquest
## Development and implementation roadmap

Binary Builds · Planning baseline from Master PRD v0.2 · Pre-production

**Fund the Android feasibility test first.** The first player milestone is a complete offline skirmish on a phone. A player should be able to scout, direct workers, build a settlement, train an army, defeat a rival or surrender, then start again. The most important early question is whether managing a growing settlement and fighting at the same time feels good on a small screen.

The title, civilization RTS direction, realistic 3D ambition, low-cost tools, Android test APK and Google Play goal are confirmed. The rest of this plan uses proposed defaults. Both supplied PRD formats agree. The workspace contains no existing game implementation. All tests and estimates below are prospective.

### Scope and timing

| Phase | Effort | Cumulative working weeks | Decision at review |
|---|---:|---:|---|
| 0 · Feasibility | 1–2 weeks | 1–2 | Which phone, renderer and visual budget can we support? |
| 1 · Playable prototype | 2–4 | 3–6 | Can a player finish a match using touch? |
| 2 · MVP vertical slice | 3–5 | 6–11 | Are players able and willing to play again? |
| 3 · Systems alpha | 4–8 | 10–19 | Can the rules and maps sustain varied, fair matches? |
| 4 · Content beta | 4–8 | 14–27 | Which content and device tiers are ready to ship? |
| 5 · Play release | 3–5 | 17–32 | Is the build safe and eligible to distribute? |

These are the PRD's sequential ranges for a small AI-assisted team. They exclude contingency. A solo beginner, original art production, device access and Play review can extend elapsed time. Re-estimate after the first device run and again after the MVP using actual task durations and asset throughput. Treat each review as a decision to proceed, iterate or reduce scope.

### 0 · Prove the phone can run the game

1. Record the test phones, OS, graphics backends and RAM. Start with the proposed Vivo V25 Pro if available. Arrange a 4 GB phone and a newer device for comparison.
2. Set up Git, a stable Godot 4 candidate, matching export templates, supported Android SDK/JDK and Blender. Keep signing material outside the repository. Export a debug APK with a temporary application ID and inspect permissions.
3. Build a repeatable 128×128 test scene. Add an angled camera, pan, pinch, selection and a scripted pass through 100 moving units total and 30 structures. Include a representative timber/stone building, terrain materials, foliage and animated figures. Record where placeholders underestimate cost.
4. Compare Mobile and Compatibility on identical camera paths and quality settings. Capture frame times, memory and visible rendering differences. Save the scene, build ID, settings and logs for future regressions.

**Exit** when the APK runs offline on a physical phone, touch is usable and a measured configuration meets the frame target below. Document the engine pin, renderer, quality floor and any revised cap. If neither passes, profile a lower-cost scene before funding art production. This benchmark measures rendering and movement. Repeat it with real AI, navigation and combat in alpha.

### 1 · Finish one match with simple assets

Use one fixed, validated map, one shared faction, one era, a fixed-angle camera and two settlements. Give each side four workers, a scout and starting food/wood/stone/gold of 200/180/100/80. Start at 10 population capacity. Treat these as editable balance values.

- Build the clock, stable entity IDs, command validation, input feedback and a headless scenario runner. Start with a 10 Hz simulation and interpolate movement. Test pause and queued orders immediately.
- Connect tap selection and movement to grid A*, shared route caching and footprint reservations. Test a blocked crossing before adding a crowd.
- Implement gathering, carrying, delivery, depletion, building, housing, training and cancellation. Use a house, stockpile, barracks and settlement first. Put cost and population checks in one place.
- Add melee and ranged combat, simple visibility and a scripted opponent that can gather, train and attack through ordinary commands. End on settlement destruction or surrender. Record results, restart cleanly and capture a mid-match state fixture.

**Exit** with recorded touch playthroughs of a win, a loss and a surrender. The player must earn and spend resources, and the opponent must be able to win without debug commands. Resolve invalid orders, blocked paths, lost payments and double refunds before adding content.

### 2 · Deliver the first player-test APK

Complete one mirrored faction, one biome, one AI and one era. Use a small set of validated seed presets until procedural generation passes alpha. Include worker, scout, militia and ranged infantry plus settlement, house, stockpile, barracks, farm and watchtower. Keep free build as a debug option.

- Replace the script with a local opponent that scouts, gathers, expands, defends and attacks using its own visibility. Add fog, threat feedback, attack-move, hold, repair, stop and retreat.
- Complete Play, Continue, settings, help, credits, HUD, minimap, selection groups, idle-worker shortcut, placement preview with confirm/cancel, tactical pause, results and replay. Separate pan from box selection. Include readable text, faction symbols, audio controls and reduced motion.
- Build the first original environment, two finished buildings and four unit visuals. Keep remaining structures readable with simpler models. Check asset rights, scale, LOD and silhouette at play distance. Include sound feedback.
- Save the full match, recover from interruption and restore after relaunch. Validate a fresh install and entire match in airplane mode. Add a guided 5–10 minute tutorial.

**Exit** with an installable APK, device logs and moderated first-time player observations. Suggested initial cohort of 10 players. Aim for at least 7 tutorial completions and at least 6 willing to start again. Record each player's time to first house or delivery against three minutes, accidental orders, points of confusion and actual replay starts. Target 15–25 minutes for a short match. If players struggle, revise controls or pacing and retest before expanding.

### 3 · Make skirmishes replayable

Implement research prerequisites, costs, timers and modifiers. Prove Era II unlocks with one economic and one military choice before extending to the proposed four eras. Have AI pay the same costs. Add difficulty through decision cadence and planning. Expose seed, difficulty and supported speed presets. Test 30–60 minute standard matches.

Generate terrain, separate walkable and buildable cells, place starts, check reachable starter resources and expansion space, then validate attack routes. Define maximum starter travel distance and acceptable difference between sides from prototype timings before running the seed suite. Cap retries and use a bundled safe map. Log rejected seeds and fallback rate so failures remain visible.

**Exit** when 100 fixed test seeds produce valid maps or a verified fallback, each difficulty can finish a match, saves preserve research and generated terrain, and the full stress test passes. Review fallback frequency and faction-independent win rates by starting side. Keep elimination as default. Prototype a monument victory only if the economy supports it.

### 4 · Freeze content and qualify the beta

Add one faction or biome at a time using shared rigs, modular architecture and data-driven bonuses. Repeat matchup tests with starting positions swapped. Compare match duration, resource advantage, victory distribution and stalls. Expand sandbox settings and accessibility. Test small screens, cutouts and tablets, old saves, interruptions, quality presets and long matches.

**Ceilings** are three factions, four biomes, 10–15 unit types, 15–20 building types and up to three AI rivals where measured headroom allows. Keep the total unit budget explicit across all sides. Cut extra opponents, visual variants, advanced formations, extra victory modes and content breadth first. Preserve working controls, reliable saves, fair navigation and stable frame times.

**Exit** with an approved content list, device matrix, migration fixtures, license manifest, credits, balance report and a release candidate with zero known critical or major defects. Recruit testers and check developer account requirements during beta or earlier.

### 5 · Release and maintain

Confirm title clearance and permanent package ID before the first Play upload. Verify current target SDK, native page size, ABI, signing, testing and production-access requirements against official guidance. Back up upload credentials securely. Build a signed AAB with increasing version code, inspect permissions, install through the internal track and test upgrades. Complete any required closed testing and production approval.

Prepare actual gameplay screenshots, icon, descriptions, privacy information, Data safety, audience, rating and ads declarations. Review pre-launch reports. Release gradually where supported. Halt distribution for crashes, save loss or match blockers and issue a corrected higher-version build. Review Android vitals and voluntary feedback monthly, and revisit platform rules and licenses before updates.

**Exit** when the authorized release is available, install and upgrade smoke tests pass, and a named owner has the release tag, recovery procedure and monitoring checklist. Keep the base match offline. Defer billing, ads, campaigns, naval play and multiplayer to separate decisions after evidence of demand.

## Engineering and verification

**One command path.** Touch and AI submit orders to the same validator. The simulation owns resources, queues, movement, vision, damage and victory. The renderer and audio consume events. Store definitions in validated data files. Keep game logic runnable without a display. Avoid runtime AI services, accounts and mandatory network dependencies.

**Save from the first playable build.** Persist schema, build and generator versions, seed, RNG, tick, world changes, stable entities, orders, ledger, queues, research, visibility, AI and timers. Write to a temporary file, validate, rotate a known-good backup and replace atomically. Test full storage, corruption, interruption and unsupported versions. Compare restored state and subsequent same-build commands. Never advance time while closed.

**Performance evidence.** Use the same seed, camera route, unit mix, device and preset for each comparison. Record build, OS, renderer, starting temperature, run duration and raw results.

| Check | Proposed target |
|---|---|
| Baseline stress | 30 FPS sustained and p95 frame time ≤40 ms over 10 minutes with 100 active units total and 30 structures |
| Thermal and battery | 30-minute mixed match without sustained collapse. Record drain and temperature by preset |
| Memory | Measure PSS on the 4 GB phone, provisional ceiling 650 MB |
| Waiting | Cold menu ≤8 s, standard load ≤15 s, typical save ≤2 s without a long freeze |
| Distribution | Aim for ≤200 MB compressed Play download from generated device splits |

When a run fails, separate rendering cost from navigation, AI and simulation time. Reduce draw calls, shadows and resolution for GPU pressure. Bound path requests and stagger AI work for CPU pressure. Retest the same run. Set any lower simulation caps before starting a match.

**Definition of done.** Every change needs integrated behavior, edge-case tests, documentation and a desktop smoke run. Repeat affected device tests for input, rendering and lifecycle changes. Register asset source, author, license, modifications and hash. Tag passing builds and retain evidence. Use the companion workbook for task dependencies and PRD tests T01–T16. Run all applicable tests again on the release candidate. Block release for any known P0 or P1 defect.

## Decisions and ownership

| Deadline | Accountable role | Decision or evidence |
|---|---|---|
| Before feasibility | Product owner | Confirm available devices and offline 1v1 as the working scope |
| End of feasibility | Engineering | Pin engine, renderer, hardware floor and measured scene limits |
| Before player tests | Design | Confirm camera, default match duration, elimination rules and tutorial script |
| After MVP review | Product and art | Choose era scope, faction themes, launch content budget and visual benchmark |
| Before public branding or Play upload | Product and release | Clear name, approve artwork, package ID, audience, privacy and business model |
| Before release | QA and release | Verify device results, store requirements, access and recovery plan |

Roles describe responsibilities and may be combined. No staffing or delivery dates are assumed. For platform checks use the [Godot Android export guide](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html), [Play target API guidance](https://developer.android.com/google/play/requirements/target-sdk) and [Play testing guidance](https://support.google.com/googleplay/android-developer/answer/14151465). Recheck at implementation time.

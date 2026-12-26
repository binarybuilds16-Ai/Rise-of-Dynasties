---
title: "Rise of Dynasties : Conquest — Master Product & Development Plan"
subtitle: "Binary Builds | Android-first realistic 3D strategy game"
date: "27 December 2026 | Version 0.2 — Named project, proposed design"
---

# 1. Executive brief

**Studio:** Binary Builds — Think. Build. Evolve

**Official game name:** Rise of Dynasties : Conquest (confirmed by the product owner).

**Series identity:** Rise of Dynasties. **Installment:** Conquest.

**Proposed game tagline:** Build. Conquer. Endure.

**Brand direction:** A distinctive historical strategy identity, with refined bronze or gold typography, stone and iron textures, and original dynasty insignia. The logo, icon and final artwork remain to be designed. Preserve the confirmed game title in the menu, splash screen, store materials and project documentation; trademark and store-name availability are not yet verified.

**Product:** Rise of Dynasties : Conquest is an original, offline-first, real-time civilization strategy game for Android. Players establish a small settlement, gather resources, develop an economy, research technologies, build armies and compete against locally simulated rival factions. The intended visual style is realistic 3D at an isometric viewing distance, not cartoon graphics.

**Commercial goal:** Build an evergreen product with repeatable matches, procedural maps and expansion potential, rather than an online service requiring constant content and infrastructure expenditure.

**Core promise:** Build a civilization your way, play anywhere, and win through economy, technology or military strategy.

**Decision:** Use the civilization RTS genre as inspiration, not a reproduction of Age of Empires. All factions, interface, unit models, level designs, names, audio and campaign content must be original or appropriately licensed. No extraction or copying of existing games.

## 1.1 Confirmed vs. proposed

| Requirement | Status |
|---|---|
| Game name — Rise of Dynasties : Conquest | Confirmed |
| Mobile RTS inspired by civilization-building games | Confirmed direction |
| Realistic 3D visual ambition | Confirmed |
| Avoid expensive APIs and use free tools or available agents | Confirmed |
| Android APK for testing and Play Store release | Confirmed |
| Godot 4, GDScript, local-first architecture | Recommended; benchmark before lock |
| Offline single-player, historical-inspired fictional factions | Proposed |
| Four eras from tribal/agricultural to late medieval | Proposed |
| Three factions, four resource types, four biomes | Proposed launch ceiling |
| Optional paid content; no pay-to-win | Proposed |
| Civilization names, exact era coverage, graphics tiers and price | Open |
| Tagline, visual identity and final package ID | Proposed; approval and clearance pending |

**Scope guard:** This file is a specification and implementation plan, not a finished engine project, APK, or production-ready game. Numbers are design targets and hypotheses, not measured results.

# 2. Market positioning and product principles

## 2.1 Audience and jobs to be done

- Players who enjoy classic economy-and-combat strategy on phones.
- Offline and travel players who dislike compulsory logins, long construction timers or always-online requirements.
- Casual strategists who want assisted controls, and experienced players who want tactical depth.
- Android users across a range of devices; older or weak devices may require reduced graphical and simulation settings or may be excluded after testing.

## 2.2 Differentiators

- Genuine real-time matches, not real-world waiting timers.
- One-time purchase options and optional cosmetic content instead of competitive spending advantages.
- Locally generated maps, AI opponents and reusable rule systems.
- Touch-first commands, tactical pause, control groups and clear contextual feedback.
- Realistic settlements in a readable strategy camera; no requirement for a costly close-up cinematic art pipeline.
- Completely playable base game without network access, ads or account creation.

## 2.3 Success metrics

| Metric | Initial validation target (not forecast) |
|---|---|
| Tutorial completion | At least 70% of moderated first-time testers |
| First useful build order | First house or resource delivery within 3 minutes of tutorial start |
| Replay interest | Majority of testers willing to start another match |
| Match length | Short 15–25 min; standard 30–60 min, sandbox open-ended |
| Reliability | No blocker crashes, freezes or unrecoverable save losses in release gate |
| Performance | Sustained 30 FPS on defined baseline stress scenario |
| Offline readiness | Fresh install and complete match with network disabled after install |
| Economics | No required server or per-player AI expenditure |

Retention D1/D7/D30, conversion, reviews and session lengths are post-launch evaluation measures. Collect aggregate voluntary testing feedback first; adding telemetry later requires privacy review. Demand and monetization are unvalidated.

# 3. Game design document (GDD)

## 3.1 Core loop

1. Start a seeded map with a central settlement, workers and limited resources.
2. Scout terrain, locate resource deposits and choose expansion locations.
3. Assign workers, gather stockpiles and construct essential buildings.
4. Train units, research technologies and advance eras.
5. Protect economic infrastructure, negotiate map constraints and confront rival factions.
6. Achieve the chosen victory condition, view statistics and start a new seed or continue the sandbox.

All match timers are simulated time, not wall-clock waiting. Construction, resource generation and combat stop during tactical pause. Offline progress while the app is closed is excluded from the initial release.

## 3.2 Modes and milestones

| Mode | MVP vertical slice | Launch candidate | Later |
|---|---|---|---|
| Tutorial | Guided 5–10 minute scenario | Expanded contextual help | Optional challenges |
| Skirmish | 1 player vs 1 AI | 1–3 AI depending on device | Team matches |
| Sandbox | Basic debug/free build | Adjustable resource and difficulty rules | Scenario scripting |
| Survival | Not needed | Optional if stable | Wave variants |
| Campaign | No | No | Original historical-inspired stories |
| Multiplayer | No | No | Separate feasibility project |
| Map editor | Internal tools only | Seed sharing | Player editor |

The MVP is a fully playable match, not a collection of mock screens. No online PvP, persistent cloud world, account system, marketplace or ranked ladder at launch.

## 3.3 Factions and progression

Three proposed original cultural archetypes, with working descriptions rather than final brand names:

- River settlements: farming and trade efficiency; less mobile heavy military.
- Highland confederacy: stone construction and defensive bonuses; slower agricultural expansion.
- Steppe settlements: scouting and mounted mobility; fewer heavy structures initially.

Use shared rigs, animation sets, modular architectural pieces and a common technology baseline. Distinct silhouettes, banners and architectural details provide identity. Bonuses should promote different strategies rather than create an inherently dominant faction.

| Era | Economy and construction | Combat and research |
|---|---|---|
| I — Founding | Camp, housing, hunting, timber stockpile | Scout, basic militia, simple tools |
| II — Agrarian | Farms, quarry, workshops, larger settlement | Spear and ranged units, resource improvements |
| III — Kingdom | Market, smithy, walls, organized production | Cavalry, armor, formations, expanded research |
| IV — Fortified realm | Advanced economic structures and monuments | Siege units, fortified defenses, specialization |

Era advancement requires a resource payment, prerequisite buildings and research time. It unlocks options but does not reset the game. Final era names, cultural representation and historical scope require approval.

## 3.4 Economy design

Core resource types: food, wood, stone and gold. Population capacity is a separate constraint, not currency. Every resource transaction is managed by the simulation ledger, with nonnegative balances, validated costs and bounded refunds.

Worker actions: gather, deliver, build, repair, idle, move, defend (if enabled), retreat. Workers gather from valid resource nodes, carry a limited load, deliver at a stockpile and resume until reassigned or depleted. Construction reserves its footprint and cost, then progresses when builders contribute. Depletion and blocked paths trigger reassignment or clear feedback.

Illustrative balancing values; edit in data files after playtests:

| Item | Food | Wood | Stone | Gold | Time |
|---|---:|---:|---:|---:|---:|
| Worker | 50 | 0 | 0 | 0 | 20 s |
| House | 0 | 40 | 0 | 0 | 18 s |
| Farm | 0 | 60 | 0 | 0 | 25 s |
| Stockpile | 0 | 70 | 0 | 0 | 25 s |
| Barracks | 0 | 120 | 20 | 0 | 45 s |
| Militia | 45 | 0 | 0 | 10 | 18 s |
| Ranged unit | 30 | 35 | 0 | 15 | 25 s |
| Era II research | 350 | 150 | 0 | 0 | 90 s |

Initial resources for standard skirmish: food 200, wood 180, stone 100, gold 80; one base, four workers, one scout. Test economy pacing and avoid unwinnable starting conditions. Proposed population cap starts at 10 and grows with housing; baseline match stress target 100 active units across map, not 100 per faction.

## 3.5 Buildings and technologies

MVP: central settlement, house, stockpile, farm, barracks and a simple watchtower. Launch ceiling (if performance and workload allow): 15–20 building archetypes including quarry, lumber yard, market, smithy, stable, archery yard, wall, gate, workshop, monument and upgraded central structures. Visual variants must not create unnecessary separate logic.

Each building definition specifies ID, faction tags, era gate, footprint, cost, build time, hit points, production/research queues, placement rules and upgrade references.

Research categories: gathering, construction, movement, armor, attack specialization, economy and settlement capacity. Technology unlocks should be displayed before spending; mutually exclusive research is optional later.

## 3.6 Units, combat and victory

MVP units: worker, scout, militia, ranged infantry. Launch ceiling: 10–15 unit archetypes including defensive infantry, mounted scout, cavalry, siege unit and builder variants. Naval combat is deferred until land warfare is stable.

Each unit has HP, movement speed, attack range, attack interval, base damage, armor tags, vision, population cost, build cost and animation identifiers. Counter relationships are communicated through accessible unit descriptions; no hidden spending advantages.

Orders include move, attack, attack-move, gather, build, repair, stop, hold and retreat. Use target validity, line of sight where applicable, cooldowns, range checks and bounded damage. Animation events present results; authoritative simulation applies them. Handle dead targets, blocked destinations and simultaneous hits consistently.

Formations: loose group in MVP; line, column and defensive formation after navigation prototype passes. Units share route corridors with formation offsets and local avoidance rather than independently recompute expensive routes every frame.

Victory: destroy or capture the rival's designated settlement, achieve a separately defined economic/monument objective, or reach a scenario-defined score/time limit (launch candidates). MVP supports elimination and surrender. Make objectives explicit at match start; avoid a softlock if a key resource is depleted.

## 3.7 Maps and world generation

Initial 128×128 logical cells (approx. 2 m per cell, provisional). Terrain is generated from seeded height fields, slope limits, biome weights and water masks. Walkable and buildable areas are distinct. Larger maps only after profiling.

Generation steps:

1. Produce terrain height and navigable regions.
2. Place starts on suitable, separated cells.
3. Allocate nearby starter food, wood, stone and gold under fairness constraints.
4. Distribute contested resources and landmark terrain.
5. Reserve expansion zones; reject isolated or inaccessible starts.
6. Build navigation graph and validate paths between key regions.
7. Persist world seed, generator version and scenario parameters.

Limit generation attempts; fall back to a validated bundled seed. Seed alone is not enough to restore a modified match: save mutable world changes too. Four candidate biomes are grassland, woodland, arid valley and alpine terrain. Rivers initially act as boundaries with guaranteed crossings; full water simulation and naval routes are later scope.

# 4. Touch-first UX and art direction

## 4.1 Screen and interaction flow

Home → tutorial / skirmish / sandbox → map and faction setup → loading → match HUD → pause/settings/save → results → replay or home.

Home menu: Play, Continue, Settings, Help, Credits. No decorative dashboards or unnecessary login. Setup: difficulty, map seed, game speed, faction and victory preset. HUD: resources and population across top, minimap in safe corner, contextual command bar at bottom, selected-unit panel and alerts. Pause menu: resume, speed, save, audio, graphics, quit with confirmation.

- Tap selects; tap terrain while selected issues move; tap enemy issues attack. Contextual command mode disambiguates gather/placement.
- Double tap selects same type locally; long press or dedicated button enables box selection. Do not make drag-select conflict with pan.
- One-finger terrain drag pans; pinch zooms; two-finger twist rotates only if enabled. Provide rotation reset and camera-to-base shortcut.
- Building placement shows footprint, cost, invalid reason and explicit confirm/cancel button.
- Control group buttons store and recall selections; selection filters and idle-worker shortcut reduce repetitive tapping.
- Tactical pause allows queued orders without spending time. Game speeds 0.5×, 1×, 2× are proposed; cap if frame budget exceeded.
- Handle gesture thresholds, notch/safe areas, varied aspect ratios, interruption/back behavior and accidental selections.
- Use scalable text, high-contrast faction indicators, icon plus text for important actions, adjustable music/SFX levels and reduced-motion option. Landscape preferred; adaptive layouts must be verified against current Play requirements.

## 4.2 Realistic 3D visual target

Aim for believable terrain, stone, timber, cloth and metal; realistic daylight and proportions; restrained color grading; readable faction markings. Detail is concentrated in environment and buildings, while distant units use simplified meshes and animation LOD. Avoid film-quality character rendering, expensive real-time global illumination and large cinematic cutscenes.

Art kit: modular timber/stone walls, roofs, doors, fences, farms, rocks, trees, riverbanks, common humanoid skeleton and original insignia. Produce an environment plus two buildings and four units before making a faction library. Use PBR albedo, roughness, normal and optional metallic maps. Verify import scale, pivot, UVs, collision bounds, LOD and animation naming.

| Feature | Low | Medium (baseline) | High |
|---|---|---|---|
| Render scale | ~0.7–0.8 | ~0.85–1.0 | 1.0 |
| Texture sizes | Mostly 256–512 | Mostly 512–1024 | Selective 2048 |
| Shadows | Short distance / minimal | One directional shadow | Longer distance |
| Vegetation | Reduced density | Instanced | Denser instancing |
| Water | Simple material | Animated surface | Optional enhanced effect |
| FPS limit | 30 | 30 default | 60 optional |

These are tuning starting points, not promises. Use static/baked light where practical, pooled effects, terrain chunks, texture atlases, mesh LOD, MultiMesh instancing, visibility range and compression; test mobile and Compatibility separately. Avoid assuming a renderer switch will preserve all shaders.

## 4.3 Asset sourcing and licenses

Prefer Blender-created modular assets and commercially usable packs from Poly Haven, ambientCG, Kenney, Quaternius or OpenGameArt. Confirm each asset's actual license, attribution, redistribution rights and any restrictions. Do not assume all items on a host have the same license. Keep source URLs, author, license text, modifications and asset hashes in an asset manifest. Audio must be original, public-domain from a verified eligible source, or licensed for game distribution; no protected music or sound from other games.

Asset pipeline: source → license check → Blender cleanup and rig → glTF/GLB export → import and LOD → prefab/scene → device benchmark → register manifest. Keep raw source in Git LFS or a backed-up asset folder if repository quota is constrained; commit optimized runtime assets and provenance.

# 5. Technical architecture

## 5.1 Technology decisions

- Engine: pinned stable Godot 4.x release with matching Android export templates, chosen after Android export smoke test. GDScript initially for simpler agent workflow.
- Visual backend: Godot Mobile renderer on supported devices; design and test a Compatibility configuration. Do not use Forward+ as the default mobile path. [1]
- Modeling: Blender; texture tooling: GIMP, Krita, Material Maker or equivalent free tools.
- Storage: local, versioned files under user://. No Supabase, Firebase, web backend, remote account, paid LLM or required Internet permission in core MVP.
- Versioning: private Git repository, feature branches, small commits, tagged builds. Git LFS only where quota and backup plan are acceptable.
- Testing: headless GDScript test runner; optionally a compatible open-source test add-on after evaluation. Physical devices remain mandatory.

## 5.2 Layered system map

```text
Touch input / HUD / menus / accessibility
              |
      Command validation + queue
              |
         Match simulation
  economy | construction | combat | research
              |
  world state + entity registry + seeded RNG
       |              |            |
  navigation      local AI     save/load
       |              |            |
   visual entity presenters + sound events
              |
    Godot renderer / Android lifecycle
```

Simulation owns gameplay truth; visuals read snapshots or events and cannot mint resources. AI submits the same validated commands as human input. No cloud endpoint. Keep simulation logic testable headlessly and keep rendering on the main thread; use worker threads only for isolated pure computations with synchronized handoff.

## 5.3 Runtime modules

| Module | Responsibilities |
|---|---|
| GameSession | State transitions, clock, match setup, pause, results |
| EntityRegistry | Stable IDs, ownership, alive state, spawn/despawn |
| CommandBus | Typed commands, validation, sequence, feedback |
| EconomySystem | Resource ledger, gather/delivery, costs, refunds, population |
| ProductionSystem | Building placement, work progress, queues, spawn checks |
| ResearchSystem | Prerequisites, era advancement, modifiers |
| NavigationSystem | Shared route planning, caching, reservations, obstacle updates |
| CombatSystem | Attack intervals, damage, counters, targeting, death |
| VisibilitySystem | Fog of war, currently visible vs explored tiles |
| AIDirector | Scouting, economic planning, defense, threat response |
| MapGenerator | Seeded terrain, resource placement, validation |
| SaveManager | Versioned serialization, atomic writes, backup, migration |
| QualityManager | Capability detection, presets, sustained FPS response |
| UI and Audio | User feedback, menus, visual and sound events |
| EntitlementService | Stub in MVP; optional Play Billing integration later |

Fixed simulation tick starting hypothesis: 10 Hz for economy/AI coordination, finer movement step as needed, interpolation on rendered frames. Avoid claiming determinism across devices without tests. Prioritize repeatable same-build seeds and commands; multiplayer lockstep is not promised.

## 5.4 Local AI without any paid API

Use state machines for worker/military tasks, and utility scoring for AI goals: food shortage, housing pressure, threat, expansion readiness, army strength, technology opportunity. Evaluate goals on a staggered cadence (e.g. 0.5–2 seconds per commander); assign finite actions and re-evaluate when blocked.

AI difficulty changes decision frequency, planning depth, mistakes and disclosed starting modifiers if desired, not omniscience. The AI observes through its own scouts/fog-of-war and uses ordinary costs and queues. Hard AI should be competent, not secretly unlimited.

Navigation starts with grid A* and route caching; profile before implementing hierarchical search or flow fields. Limit queued path requests, invalidate touched regions after construction, avoid per-frame replanning and give stuck units a bounded recovery path. Use spatial partitioning for proximity, vision and target queries. Don't rely on expensive per-unit rigidbody physics for ordinary movement.

## 5.5 Data contracts

Use Godot Resources or validated data tables for static definitions and plain serializable values for runtime saves. Keep IDs stable and schema versioned. Example conceptual schemas:

```json
{
  "unit_id": "worker_basic",
  "cost": {"food": 50, "wood": 0, "stone": 0, "gold": 0},
  "hp": 50, "speed_mps": 2.5, "population": 1,
  "roles": ["gather", "build", "repair"],
  "required_era": 1, "scene_id": "worker_common"
}
```

```json
{
  "schema_version": 1,
  "build_version": "0.1.0",
  "generator_version": 1,
  "seed": 47123,
  "tick": 12000,
  "scenario_id": "standard_skirmish",
  "players": [],
  "entities": [],
  "resource_node_deltas": [],
  "pending_commands": [],
  "rng_state": {},
  "visibility_state": {}
}
```

Actual saves must include player ledger, queue progress, research, ownership, health, positions, unit orders, AI state, world changes and relevant timers. Validate range/type/IDs and check file bounds. Save atomically using temporary file then rename, maintain at least one prior valid slot, handle full storage and interruptions. Reject incompatible future saves clearly; provide migration tests. No executable serialization from untrusted input.

Local command examples: select is UI-only; move(unit_ids, destination), construct(type, cell, builder_ids), train(building_id, unit_id), research(building_id, tech_id), attack(unit_ids, target_id), cancel(queue_id), save(slot_id). Commands validate ownership, state, availability, cost and limits before mutation. UI receives result and explanatory error code. This is an internal API, not HTTP.

## 5.6 Proposed project layout

```text
rise-of-dynasties-conquest/
  project.godot
  export_presets.cfg          # no credentials
  AGENTS.md                   # agent constraints and test gates
  README.md
  docs/
    PRD.md
    ARCHITECTURE.md
    DECISIONS.md
    TEST_PLAN.md
    ASSET_LICENSES.md
    RELEASE_CHECKLIST.md
  scenes/
    menu/ match/ units/ buildings/ terrain/ ui/
  scripts/
    core/ simulation/ commands/ world/ pathfinding/
    economy/ combat/ ai/ saving/ quality/ ui/
  data/
    units/ buildings/ factions/ technology/ biomes/
  assets/
    models/ textures/ animations/ audio/ fonts/ icons/
  tests/
    unit/ integration/ scenarios/ benchmark/
  tools/
    validate_data/ export/ asset_audit/
  .github/workflows/
  .gitignore
```

Exclude .godot caches, build output, signing files, credentials and private logs. Keep export presets sanitized. Depend on engine features first; new packages require license, maintenance and compatibility checks.

# 6. Mobile performance and reliability budget

Baseline device proposal: user's Vivo V25 Pro (Android 14 context), plus a borrowed 4 GB lower-end phone and a newer high-end device. Device RAM and actual graphics backend must be recorded; emulators complement but do not replace physical profiling.

| Benchmark | Initial target / gate |
|---|---|
| Stress map | 128×128 cells, 100 total active units, 30 structures |
| Baseline frame rate | 30 FPS sustained; p95 frame time <= 40 ms over 10 minutes |
| High tier | Optional 60 FPS; no requirement to support all units at ultra |
| Memory | Working set provisional <= 650 MB on 4 GB device; measure PSS |
| Startup | Menu <= 8 s on baseline after cold start |
| Match loading | <= 15 s for standard seed |
| Save | <= 2 s typical, no long UI freeze or corruption |
| Initial Play download | Aim <= 200 MB compressed; budget based on actual generated split |
| Thermal | 30 minute mixed match; no persistent collapse below quality floor |
| Battery | Record 30 minute drain and temperature; compare presets |

If baseline fails, first reduce draw calls, AI/nav updates, shadows, resolution and map/active-unit cap. Do not scale down simulation rules or fairness silently mid-match. Use sustained frame metrics plus hysteresis to avoid visual quality oscillation. If profiling shows GDScript is the bottleneck, optimize algorithms first; only then investigate a narrowly scoped native extension.

Lifecycle: pause or safe-save on backgrounding, audio focus handling, resume without double ticks, recover interrupted writes, respond to Android back and low-memory conditions. Crash logs kept local for MVP and shareable voluntarily. No sensitive permissions or device identifiers needed.

# 7. Development plan and acceptance gates

The following effort is an illustrative planning range for a small AI-assisted team, not a promised completion date. A novice solo developer may need substantially longer. Agents do not substitute for manual game testing or original art direction.

| Phase | Estimated effort | Deliverable / exit gate |
|---|---|---|
| 0 — feasibility | 1–2 weeks | Engine installed, Android export on real phone, 3D benchmark with moving units, renderer choice recorded |
| 1 — gameplay prototype | 2–4 weeks | One faction, economy, placement, navigation, basic combat; complete local match |
| 2 — vertical slice | 3–5 weeks | Original visual kit, touch HUD, basic local AI, save/load, tutorial, playable APK |
| 3 — alpha systems | 4–8 weeks | Four eras, research, procedural map fairness, skirmish settings, tested 100-unit stress case |
| 4 — content & beta | 4–8 weeks | Up to three factions, biome variants, balance, accessibility, optimization, stable save migration |
| 5 — Play release | 3–5 weeks | Signed bundle, listings, policies, closed test where required, production access and staged rollout |

Indicative total 17–32 working weeks before contingency, subject to scope and testing. Cut content before sacrificing stable controls, navigation, saves and performance. Release blockers cannot be waived merely to meet a timeline.

## 7.1 First seven working sessions

1. Install stable Godot, Blender, Git, Android SDK/JDK matched to export docs; create repo and README.
2. Create test scene with original primitive terrain, camera and touch gestures; run desktop.
3. Export debug APK to the Vivo and record renderer/FPS/memory; choose initial baseline.
4. Implement entity registry, resource ledger and validated commands; add unit tests.
5. Add worker gather/deliver loop, building footprint and path recovery.
6. Add militia/ranged combat, enemy AI goal loop and fog prototype; run a complete match.
7. Review milestone, save/load, benchmark and backlog. Only then expand art and factions.

## 7.2 Priority backlog and definition of done

P0: engine export, touch camera/selection, economy, building, training, pathfinding, combat, AI, win/lose, save/load, tutorial, settings, Android lifecycle and performance. P1: more eras/factions, seed generation variants, accessibility refinements, sandbox, balancing and asset polish. P2: survival, optional cosmetic packs, campaigns, advanced trading, weather effects, naval content and multiplayer feasibility.

A feature is done only when it has a clear behavior, working integration, tests for edge cases, updated documentation, accepted device metrics where relevant, reviewed assets/licenses and no blocker regression. Placeholder art is fine in early prototypes but not in production listing screenshots.

# 8. Free AI-agent workflow

Use ChatGPT/Codex and Google Antigravity as coding assistants for a local native Godot repository; Google AI Studio for design reviews and isolated GDScript tasks. Optional free agents may help, but allowances vary and no unlimited use is assumed. Do not put any external AI credentials in game runtime.

- Maintain PRD, architecture, decision log and AGENTS.md in repo.
- One issue per subsystem, one agent branch at a time unless merges are explicitly coordinated.
- Agent reads current project, checks installed engine/version and writes a small plan before modifying files.
- Implement thin vertical slices, avoid regenerating the project or replacing working systems.
- Run headless tests and desktop smoke test on every meaningful change. Run device test for gestures, graphics or lifecycle changes.
- Verify each claimed result with logs or observed behavior; cannot label doing so as passed without executing.
- Commit working milestones and retain rollback tags. Never commit credentials or let agents blindly install arbitrary dependencies.
- Manual review of AI-written code, licenses, game feel and build behavior remains required.

# 9. Quality assurance

| ID | Scenario | Expected result |
|---|---|---|
| T01 | Gather, deposit, train, cancel | Resource ledger correct; no duplicate refunds |
| T02 | Invalid location, overlap, insufficient funds | Reject without mutation; helpful feedback |
| T03 | Target dies while attacking | Retarget or idle safely; no invalid references |
| T04 | Units blocked by buildings or narrow path | Bounded recovery; no endless CPU loop |
| T05 | Population cap or blocked spawn | No lost payment; queue waits or valid refund |
| T06 | Save at battle, reload | Equivalent state, queues and timers |
| T07 | Corrupt, outdated or interrupted save | Backup recovery or clear non-destructive error |
| T08 | 100 generated seeds | Accessible fair starts or known-safe fallback |
| T09 | AI on easy/normal/hard | Completes economy loop and can finish matches |
| T10 | Airplane mode, cold launch and match | Complete offline play; no blocking login |
| T11 | Pause, background, lock, resume | No duplicate simulation, lost orders or audio issue |
| T12 | 30-minute stress match across presets | Target metrics recorded; no thermal collapse |
| T13 | Small phone, display cutout, tablet | Controls accessible; no clipping or overlap |
| T14 | Old save upgrade and new install | Save migration or safe documented behavior |
| T15 | APK install and signed AAB internal track | Correct identity, versioning and permissions |
| T16 | Accessibility and gesture ambiguity | Feedback, readable text, no accidental spending |

Automate economy, command validation, generation, AI scenario runs, serialization and balance sanity checks. Use seeded integration matches and replay logs for debugging. Manual playtest controls with unfamiliar players. Severity: P0 crash/data loss/security; P1 cannot complete match/major control or sustained performance failure; P2 visual/usability defect; P3 polish. Release with zero known P0/P1 failures and documented remaining defects.

# 10. Android and Google Play distribution

## 10.1 Setup and release checklist

1. Install chosen stable Godot and exact matching export templates. Configure the supported JDK, Android SDK/build tools and Gradle workflow from the official version-specific export guide. [2]
2. Select permanent package ID after ownership and availability checks (proposed com.binarybuilds.riseofdynasties.conquest); do not publish placeholder accidentally. Use versionName and monotonically increasing versionCode.
3. Develop debug APK for direct sideload tests; inspect permissions. Use arm64-v8a for modern release; add other supported ABI only after verification.
4. Configure target SDK to current Google Play requirement; as of the cited guidance for 31 Aug 2026, API 36 is required for ordinary new phone apps and updates. Re-check at release; min SDK is separately decided through device support. [3]
5. Verify native library compatibility and page-size requirements using appropriate Android toolchain and Play Console checks. Test on eligible modern devices.
6. Generate release upload key; store encrypted backups offline. Use Play App Signing as appropriate, keep upload credentials outside Git, never share key passwords with AI agents.
7. Export signed release AAB (Play uses bundles for new apps; debug APK is not the release deliverable). Verify with supported tooling, upload to internal test and install through Play. [2]
8. Prepare original Rise of Dynasties : Conquest icon, feature graphic, screenshots from the actual build, store descriptions, contact and privacy information; complete content rating, target audience, ads and Data safety declarations based on actual data handling.
9. Play Console developer fee is US$25 one-time per official signup guide, subject to payment conversion/taxes. Complete identity/device verification where applicable. [4]
10. For personal accounts opened after 13 Nov 2023, the cited current policy requires 12 opted-in closed testers continuously for 14 days before applying for production access. Actual testing and approval still required; recruit testers early and recheck rules. [5]
11. Complete policy and pre-launch reports, resolve errors, release gradually where supported, monitor Android vitals and user reports. Roll back via safer updated build / halt rollout rather than decrement versionCode.

Updates: Git tag → reproducible build → test APK → signed AAB with higher versionCode → internal track → release. Git push alone does not change installed Android binaries. Do not use unreviewed remote code loading to bypass Play updates.

# 11. Monetization, cost and evergreen operations

Proposed launch: free offline base game; initially no ad SDK or billing until gameplay is proven. Later evaluate optional ad-free upgrade, cosmetic packs and original scenario expansions. Rewarded ads only as optional nonessential extras and away from active matches; offline users remain playable. Never tie combat strength to purchases. Purchases of digital goods need appropriate Play billing/policy review; offline entitlements require a designed restore and verification flow. No subscription required for core gameplay.

| Expense | Lean approach |
|---|---|
| Engine and modeling | Godot MIT license and Blender; no engine fee |
| Coding support | Existing subscriptions and available free usage; no guarantee of unlimited quotas |
| Runtime AI, databases and servers | Zero required for offline base game |
| Asset licenses | Zero target with suitable original/free assets; paid optional |
| Version control | Free allowance usage; LFS/quota and backups monitored |
| Publishing | US$25 one-time Play Console fee if new account; currency/tax may vary |
| Testing | Existing/borrowed devices; optional hardware expense |
| Marketing and time | Not zero in practice; organic launch and real playtesting effort |

No lifetime earnings guarantee. Validate demand with a polished prototype and small genuine user cohort before building all factions. Estimate gross revenue only using observed retention, conversion and ad fill; no guaranteed monthly amount.

Evergreen operating plan: monthly review crash reports and feedback, periodic device/SDK compatibility patch, annual policy/asset-license review, balance patches only where justified. Keep offline mode functional if monetization providers change. Maintain versioned saves and a clean build toolchain. Do not add online features until player demand and cost are demonstrated.

# 12. Risks and scope decisions

| Risk | Severity | Mitigation |
|---|---|---|
| Realistic visuals exceed GPU/thermal budget | High | Benchmark on phone before art buildout; scalable assets; reduce map density |
| RTS pathfinding and crowd congestion | High | Small scenarios, shared routes, bounded requests, stress tests |
| AI opponents are unfun or unfair | High | Utility AI, explicit rules, repeated matchup playtests |
| Project too large for solo beginner | High | One playable faction before adding content; gates and cut list |
| AI-generated code looks complete but fails | High | Run tests, examine logs, commit small slices |
| Asset infringement or missing attribution | High | Provenance manifest; reject unlicensed content |
| Play rejection or delayed production access | Medium–high | Early policy review, testers, signing and target SDK checks |
| Local save corruption | High | Atomic saves, backup, migration, interruption tests |
| Revenue below expectations | High | Prototype validation; no recurring mandatory server expenses |
| Tool quotas / changing free tiers | Medium | Local source of truth, alternatives, no production dependency on coding agents |

## 12.1 Open decisions before full production

1. Trademark and storefront name clearance, logo, tagline approval and original faction lore. The project title itself is confirmed.
2. Era scope: four ancient-to-medieval eras as recommended, or a different timeline.
3. Visual benchmark quality and minimum supported hardware from actual phone tests.
4. Fixed versus adjustable rotating camera, match duration presets and default victory condition.
5. Final launch content count after the vertical slice.
6. Monetization choices, target age group and privacy approach.
7. Whether future multiplayer, campaigns, naval units and PC release belong in the roadmap.

**Recommended next action:** With the game name finalized, approve the feasibility stage only. Build and measure the Android prototype with a realistic environment and one functional match loop before committing to the full game.

# 13. Reference sources and verification notes

Official references checked for engine and publishing details on 26 December 2026. Recheck applicable policy and engine documentation when actually exporting or publishing.

1. Godot renderer overview: https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html
2. Godot Android export guide: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html
3. Android Developers target API requirements: https://developer.android.com/google/play/requirements/target-sdk
4. Play Console signup and fee: https://support.google.com/googleplay/android-developer/answer/6112435
5. Play Console testing requirements: https://support.google.com/googleplay/android-developer/answer/14151465
6. Godot engine license and required notices: https://godotengine.org/license/

Revision 0.2 records the confirmed title and proposed branding; the gameplay scope, technical recommendations, tests, costs and schedule from revision 0.1 are retained. Design and engineering choices in this document are proposed by the author; references support specific platform facts, not projected performance, timelines or commercial outcomes.

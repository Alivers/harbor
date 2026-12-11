# Harbor Redesign Review & T3 Iterations

## Everyday Developer Jobs (Task Analysis)

Harbor's user is a macOS developer running local containers, images, networks, volumes, and a small Kubernetes cluster every day — jumping into the window dozens of times between an editor, browser, and terminal. Below are the 8 highest-frequency jobs, what must be legible at a glance, and where the two originals create friction.

| Everyday job | What the user needs at a glance | Original `Chart.dc.html` | Original `Logbook.dc.html` | Main friction / slowness |
|---|---|---|---|---|
| **1. "Is everything up?"** | Engine status, running vs. unhealthy count, cluster health, and what needs action — in under 1 second (0 clicks). | 0 clicks to scan, but requires visually hunting across 5 zones at ~0.81× scale for thin red borders (`queue`, `worker-2`). No rollup count. | 0 clicks for the 4 pinned cards, but `queue` is not pinned and live state is mixed into append-only history, so you cannot tell what is still up. | Neither original answers "is everything healthy?" with a single glanceable pulse; problems hide in corners or off-screen scrollback. |
| **2. Find a container and open its logs or a shell** | Type 2–3 letters (`⌘K`) and jump straight into Logs or Shell without detouring through an Overview panel. | 3+ steps: click search (`⌘K`), type, Enter (always opens `Overview`), then click `Logs` (or dead `Shell` button). | No search bar at all. Must scroll for an old log card or type `logs web-api` (12+ keys + Enter). No interactive shell workflow. | Too many clicks to reach the #1 debugging view (Logs/Shell); search only navigates instead of offering direct actions. |
| **3. Open the app on `localhost:port`** | See published ports immediately and launch `http://localhost:port` in 1 click. | Impossible as built: clicking `:8080` opens a generic inspector (`Stop / Shell / Restart / Delete`) with no Open URL action. | Must scroll to the old `web-api started` card (disappears as history grows); `Open localhost:8080` is not wired, and `:5432`/`:9000` are hidden. | Opening a local web service should be a 1-click reflex from the main screen, never buried in history or an inspector. |
| **4. Restart something that crashed** | Immediately see *what* crashed, *why* (root cause / stopped dependency), and the 1-click recovery action. | Must spot `queue` on the map, click it, then click a dead `Restart` button; logs show `web-api` instead of `queue`'s crash error. | Crashing `queue` is absent; `worker-2` has an unwired (and CLI-invalid) `Restart worker-2` button. | Error, cause, and recovery are separated; users have to hunt for crashed containers and then dig into logs separately. |
| **5. See why a cluster is degraded** | See `cluster-dev · 2/3 ready`, which node failed (`worker-2`), the concrete failure line (`containerd timeout`), and valid 1.7.1 next steps. | 3 clicks (`cluster-dev` → `worker-2` → `Logs`), which shows hardcoded `web-api` logs and wrongly offers `Start/Stop/Restart/Delete` on a k8s node. | Top card says `worker-2 stopped after boot` (good), but hides the error log and offers an invalid `Restart worker-2` button. | Users need the failure reason paired with valid Apple Container 1.7.1 node actions (`Logs`, `Exec`, `Write kubeconfig`), never broken restart buttons. |
| **6. Run, pull, or build an image** | One obvious entry point (`⌘N`) or quick starter with exact CLI command preview before running. | Completely missing — no Run, Pull, or Build button or command bar anywhere. | Must recall and type full `container` CLI syntax into the bottom bar (`image pull …`, `build -t … .`). | Chart is read-only for creation; Logbook forces memorization of flags for common Run/Pull/Build tasks. |
| **7. Clean up disk space** | See reclaimable GB at a glance (unused images, unused volumes, build cache) and prune safely without touching in-use resources. | Must squint at `+11 · 2.9G unused` and `cache · unused` at the bottom of the map; clicking gives a broken `Delete` button with no disk breakdown. | Must know and type `system df`, with no reclaimable-space badge or safe prune controls. | Disk pressure is invisible until something fails; no safe, guided breakdown of what will be kept vs. removed. |
| **8. Check what changed since last time** | After returning from an editor or waking the Mac, see the last few events (crashes, failed pulls, starts) without losing context. | Missing — a purely spatial map has no temporal memory of what just happened. | Shows chronological history, but newest entries sit at the bottom behind tall expanded cards with no "since last visit" boundary. | Chart lacks a change log; Logbook buries the newest events below older tall cards. |

---

## Critique of the Originals

### Direction A: `Chart.dc.html`

**What works**
- Genuinely escapes the OrbStack sidebar-plus-list mold. The schematic map of thin wires, network buses, dashed zones, and compact 28 px monospace chips fits a local container tool well.
- Fine visual texture and restrained mono-plus-orange palette work cleanly in both dark and light appearances.
- Search-to-fly, clickable minimap, and the accessible `List` view give the spatial model a solid foundation.

**What does not work**
- **Weak type differentiation and misuse of state green:** Ports, containers, volumes, images, machines, and cluster nodes all share the same 6 px dot/square. Volumes (`pgdata`, `app-config`) and images (`web-api:dev`, `postgres:17`) display green "ok" dots even though storage and images are stateless resources (violating the rule that networks and volumes stay neutral, told apart by icon and label).
- **Wire crossings and no selection tracing:** Image provenance wires cut vertically across containers and the `default` network bus, and engine-to-bus arcs sweep across container rows. Selecting a chip does not highlight its connected neighborhood or dim unrelated wires.
- **No true semantic zoom:** Switching between Overview and Region mostly scales the same chips without surfacing richer operational detail in Region or focusing tightly on a resource's graph in Detail.
- **One-size-fits-all, non-functional inspector:** Every selected chip shows the exact same `Start/Stop`, `Shell`, `Restart`, `Delete` buttons — including ports, volumes, images, and Kubernetes cluster nodes (which Apple Container 1.7.1 does not allow starting/stopping/restarting). All tabs display hardcoded `web-api` data, and the `exec` bar is static text rather than an interactive input.
- **Missing everyday workflows:** No top-level health rollup or issue triage, no 1-click `localhost:port` open, no Run/Pull/Build entry point, no disk cleanup workflow, no recent-changes view, an empty top-left canvas void, and clicking an item in `List` view yanks keyboard/VoiceOver users back to the map.

---

### Direction B: `Logbook.dc.html`

**What works**
- Strong core premise: making every action transparent as an exact `container` command with `Run again` builds CLI fluency and auditability without turning into a raw terminal.
- Pinned shelf + timeline filters + bottom command bar establish a clear mental model for pairing live objects with command history.

**What does not work**
- **Chunky scale and oversized type:** Uses 20 px shelf metrics, 18 px stat tiles, 16 px card titles, 14 px body paragraphs, a 44 px / 15 px command input, and a 1520 px tall frame rather than a compact `1440 × 900` desktop window.
- **Palette violations and no light mode for mono:** Exposes the older `palette` prop (`graphite`/`paper`/`tide`/`mono`) instead of `appearance` (`dark`/`light`), and `mono` injects a saturated periwinkle `--info: #A5B4FC` accent while placing an orange primary button on every single card.
- **Weak link between live state and history:** Clicking a pinned card only switches to a broad category filter (`Containers` / `Clusters`) instead of scoping to that resource. Running commands appends a generic "Demo only" card without updating the pinned shelf, and card action buttons are unwired.
- **Slow daily workflows:** Newest events sit at the bottom with no "since last visit" boundary; no search bar across entries; no 1-click port open, logs, or disk cleanup on the live strip; cards cannot collapse; and `Restart worker-2` is invalid for Apple Container 1.7.1 cluster nodes.

---

## Changes Made in the T3 Versions

### `ChartT3.dc.html`

1. **Zero-click health pulse & 1-click issue triage strip:** Header shows a live health rollup (`4/6 containers up · 2 issues`), and a slim 31 px attention strip appears directly underneath *only* while issues exist — surfacing each problem's root cause right next to its next step (`queue: crash ×4 · redis stopped` → `[Start redis]` `[Logs]`; `worker-2: cluster-dev · containerd timeout` → `[See why]` `[Logs]`). Fixing both collapses the strip to zero height.
2. **1-click `localhost:port` launch directly on the Chart & List:** Port chips (`:8080 → 80 ↗`, `:5432 → 5432 ↗`, `:9000 → 9000 ↗`) split cleanly into a direct 1-click browser launch target and a `···` inspect trigger; `List` view and search results also expose inline `:port ↗` buttons.
3. **Keyboard-first search with direct `Logs` & `Shell` actions:** The `⌘K` search box matches names, ports, IPs, states, and kinds, and renders inline `[Logs]`, `[Shell]`, and `[:port ↗]` buttons right on each result row so opening logs or a shell takes one search + one click. Inspector tabs display shortcut hints (`1`–`5`), `⌘N`, `⌘L`, `⌘0`, and `Esc` (UI hints only; no global keydown handlers).
4. **Neutral kind icons, clean `1620 × 940` routing, and graph tracing:** Added 12 px inline stroke SVG icons for all 8 resource kinds. Volumes, images, and services remain strictly neutral; state dots apply only to stateful resources. Organized 6 aligned zones with top/bottom wire anchors, bus junction dots, connected-graph highlighting on selection, a `Live / All wires` toggle, and inline sparklines at Region/Detail zoom.
5. **Run / Pull / Build popover (`+ New ⌘N`), Disk Cleanup, and Changed-since-last-visit:**
   - `+ New ⌘N` opens a compact 3-tab popover (`Run` / `Pull` / `Build`) with live `$ container …` preview that adds live containers, ports, or images straight onto the Chart.
   - Bottom-right utility pills surface `4.8G reclaimable` (opens a safe breakdown popover to prune unused images, unused volumes, or BuildKit cache — also accessible from `Clean up` on the Images zone header) and `Changed · 4` (opens a timestamped feed of recent events that click straight to the affected resource).
6. **Kind-aware, fault-first inspector & in-place `List` view:** Clicking an unhealthy resource (`queue`, `worker-2`) opens directly on the `Logs` tab with root-cause banner and valid 1.7.1 actions (cluster nodes expose `Logs`, `Write kubeconfig`, `Shell`, and inline `exec` — never container restart). In `List` view (`⌘L`), filter pills and inline `Logs`/`:port ↗` actions work alongside the inspector without bouncing back to the map.

### `LogbookT3.dc.html`

1. **Compact `1440 × 900` window & strict mono + signal orange (dark/light):** Fits cleanly inside `1440 × 900` with internal scrolling, tight 10.5–12.5 px typography, `appearance` (`dark` / `light`) using exact README tokens (>= 5.1:1 contrast across all pairs), zero blue `--info`, and signal orange reserved for prompts, active scope, `Run ↵`, and urgent failure recovery.
2. **Actionable `Live` rail (1-click ports, logs, restart, cluster "Why?"):** Replaced the bulky 140 px shelf with a compact horizontal `Live` rail of resource chips featuring sparklines and visible 1-click primary actions right on each chip (`web-api` → `[:8080 ↗]` `[Logs]`, `queue` → `[Restart]` `[Logs]`, `cluster-dev` → `[Why?]` `[Nodes]`, `redis` → `[Start]` `[Logs]`). Clicking a chip's name scopes the ledger to that resource and opens a slim live-action bar (`Start/Stop`, `Logs`, `Shell`, `Stats`, `Unpin`).
3. **Newest-first ledger with `Earlier · before last visit` boundary:** Reversed the timeline to newest-first so the latest failures and activity sit immediately at the top without scrolling, separated from earlier session entries by a crisp hairline divider with `NEW` tags and a `Mark seen` action.
4. **Disk space badge & safe interactive cleanup:** Header surfaces `4.8G unused` next to `1.7.1`. Clicking it runs `container system df`, displaying a compact storage table with safe 1-click `[Prune images (2.3G)]`, `[Prune volumes (652M)]`, and `[Clear build cache (1.8G)]` actions that update the header badge live.
5. **Fast Run / Pull / Build & command search:** Added inline `⌘F` command/output search, `Detailed / Compact` density toggle, per-card collapse, and quick-starter chips above the `⌘K` composer (`+ Run nginx`, `Pull image`, `Build image`, `Clean up disk`, `logs queue`, `image ls`) with live shorthand-to-CLI resolution preview (`→ container …`) and real state updates on execution.

---

## Round 2: telling resource kinds apart

### Verdict on the two questions

1. **Can a developer tell containers, networks, volumes, images, VMs/nodes, and ports apart at a glance without colour (both at overview and zoomed in)?**
   - **Mostly yes, with four subtle gaps that blurred shapes at ~0.85× overview zoom:**
     - **Containers vs. Ports:** `.chip` was still `border-radius: 7px` (rounded) while the legend drew containers as crisp square-cornered boxes (`3px`) and ports (`.chipgrp`) were also `7px`, so without colour, containers and ports looked too close in silhouette.
     - **VMs / cluster nodes:** The `2px` inset `.hostbar` (`top: 5px; bottom: 5px`) shrank to ~1.7 px at overview zoom — too faint to read as a host bar in grayscale.
     - **Images vs. Volumes inside Storage:** The `3px` stacked-card shadow on images used `var(--border)`, which nearly vanished against the dark tray, and the single `Storage · images and volumes` tray had no inline row sub-labels separating the images row from the volumes row.
     - **Services & Toast overlap:** Service chips (`container.local`, `ghcr.io`) had transparent borders/fills so they looked like plain text, and the bottom-center toast (`bottom: 14px`) overlapped the new bottom-left legend (`left: 346px; bottom: 12px`).

2. **Is hiding mount wires by default a loss for everyday developer jobs?**
   - **Partially yes for Jobs 1 & 7 (stateful mental model & safe disk cleanup), though hiding full cross-zone lines by default is the right call to avoid spaghetti crossings.**
   - Moving volumes into the single `Storage` tray meant drawing full-length mount wires by default would cross `redis`, the `default` bus, and the `default`/`backend` gutter. However, hiding mounts completely left containers like `postgres` and `billing` looking identical to stateless containers (`worker`, `queue`), and left mounted volumes sitting beside unused volumes in Storage without a clear visual split.

### What changed in `ChartT3.dc.html` and why

1. **Sharper, colour-independent silhouettes matched 1:1 to the legend:**
   - **Containers (`.chip.k-c`):** True square-cornered `4px` chips (matching the legend).
   - **Ports (`.chipgrp`):** D-shaped ingress plugs (`border-radius: 3px 999px 999px 3px`) with a flat left entry edge and rounded right `↗` cap, unmistakable from containers and pills even in monochrome.
   - **VMs & cluster nodes (`.chip.k-m`, `.k-n`, `.k-e`):** Full-height `3.5px` left spine bar (`top: 0; bottom: 0`), tinted `--bad` when unhealthy (`worker-2`) and `--accent` when selected.
   - **Images (`.chip.k-i`):** Higher-contrast stacked-card back-edge using `var(--wire)` so the layered silhouette holds at 0.85× zoom in both dark and light modes.
   - **Services (`.chip.k-s`):** Subtle `dotted` hairline outline so `container.local` and `ghcr.io` read as clickable chips without competing with containers or VMs.
   - **Search (`⌘K`) & List (`⌘L`):** Added compact neutral kind tags (`ctr`, `vol`, `img`, `vm`, `node`, `port`) so kind recognition stays consistent off the map too.
2. **Storage tray structure & dashed-vs-solid reclaimability:**
   - Split the `Storage` tray visually with quiet uppercase row labels (`Images · stacked templates` and `Volumes · 3 mounted (solid) · 2 unused (dashed)`) separated by a hairline divider and clear horizontal grouping between mounted and unused volumes.
   - Unused images (`+9 unused`) and unused volumes (`cache`, `tmp-scratch`) use **dashed outlines**, making safe cleanup targets immediately legible without colour.
   - Shifted newly pulled/built image slots to `y: 716` (above the divider) and volumes to `y: 790` so every chip stays above the minimap at overview zoom.
3. **Mount visibility without wire spaghetti:**
   - Containers that mount volumes (`web-api`, `postgres`, `worker`, `billing`) now carry a tiny neutral **cylinder mount indicator + count** separated by a hairline inside the chip (and announced in `aria-label`), so stateful containers stand out at a glance with zero crossing wires.
   - Upgraded the wire toggle from `Live | All wires` to **`Live | Mounts | All`** so developers can toggle mount wires on/off in 1 click without image-provenance noise, and added midpoint **`rw` / `ro` pills** on traced mount wires when a container or volume is focused.
4. **Layout polish:** Moved the status toast to `bottom: 50px` so it never collides with the bottom legend bar.

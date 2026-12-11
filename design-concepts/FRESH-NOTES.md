# Harbor Fresh Concept — Switchboard

## 1. Starting from the User: Everyday Developer Jobs

Harbor's primary user is a macOS developer running local containers, OCI images, networks, virtiofs volumes, a BuildKit builder, Linux machines, and a small local Kubernetes cluster (`container cluster`) every day. They alt-tab into Harbor for 3–20 second bursts between an editor, browser, and terminal.

Before choosing any layout or visual metaphor, we break down their nine highest-frequency jobs, the exact latency budget each job demands, and where conventional layouts create friction:

| # | Everyday Developer Job | Target Effort | What Must Be True Immediately | Why Conventional / Earlier Layouts Slow This Down |
|---|---|---|---|---|
| **1** | **Pulse check ("Is everything up?")** | **0 clicks, < 1 s** | Engine state, container counts, cluster readiness, VM count, and every active fault visible in one glance without scrolling or switching tabs. | Sidebar+list apps split containers, clusters, and VMs across separate pages. Spatial maps require hunting across scaled zones; log timelines mix current health into past output. |
| **2** | **Fix a crashing container** | **1 click** | See *what* crashed (`queue-worker`), *why* (`redis` is stopped), and execute recovery (`Start redis + restart` or `Restart`) right next to the failure line without losing sight of the other networks. | Finding the crash, opening logs, noticing the stopped dependency on another network, closing the drawer, and starting the dependency takes 5–7 clicks in typical tools. |
| **3** | **See why a Kubernetes cluster is degraded** | **1 click** | See `cluster-dev · 2/3 ready`, which node failed (`worker-2`), the concrete failure (`containerd socket timeout`), and strictly valid Apple Container 1.7.1 actions (`Logs`, `Stats`, `Inspect`, `Shell / Exec`, `Write kubeconfig` — never an invalid node restart). | Hiding clusters behind a separate tab delays discovery; treating cluster nodes like ordinary containers invites broken lifecycle buttons that Apple Container 1.7.1 rejects. |
| **4** | **Open a published port (`localhost:port`)** | **1 click** | Every published host port (`:8080`, `:8443`, `:9000`, `:5432`) acts as an explicit 1-click front door, both in a dedicated Ingress strip and inline on its container. | Burying ports inside container metadata or an inspector tab forces extra clicks for the most frequent browser-testing reflex. |
| **5** | **Find a resource & open its Logs or Shell (`exec`)** | **1 click** (visible) or **2–3 keys + 1 click** (`⌘K`) | Direct `[Logs]` and `[Shell]` triggers on every runnable workload; typing in the top finder simultaneously filters the whole workspace *and* exposes inline `[Logs]`, `[Shell]`, and `[:port ↗]` actions. Wide monospace console so log lines and `ps`/`env` output do not wrap awkwardly. | Narrow 340 px right-hand drawers crush 120-character JSON logs and shell tables; forcing users through an `Overview` tab before `Logs` wastes clicks every time. |
| **6** | **Trace runtime wiring (networks, ports, volumes, images)** | **0 clicks** for network grouping; **1 click** to trace cross-links | See at a glance which network a container sits on, which volumes it mounts (`rw`/`ro`), and which image built it — and click any object to illuminate its connected neighbors across all resource kinds. | Sidebar+list apps sever relationships completely (volumes live on another screen from containers). Full-canvas wire diagrams suffer from wire crossings, zoom tax, and empty space. |
| **7** | **Run, pull, or build** | **1 click (`⌘N`)** | One obvious `+ New` entry point (plus per-network `+` and per-image `Run` shortcuts) with live `$ container …` CLI preview, without obscuring the running workspace while filling out ports and names. | Modal overlays cover up existing port mappings and container names right when the user needs to check for collisions. |
| **8** | **Clean up disk space safely** | **1 click** | Persistent header pressure gauge (`4.8G freeable`) opens a `container system df` breakdown separating *protected in-use* storage from *reclaimable* unused images, unattached volumes, stopped containers, and BuildKit cache. | Disk usage stays invisible until pulls fail; generic delete buttons make developers nervous about accidentally deleting a mounted volume or active image. |
| **9** | **See what changed since last visit** | **1 click** | A delta indicator (`Δ 4 new`) shows recent crashes, failed pulls, starts, and prunes newest-first with a clear `Earlier · before last visit` boundary, exact CLI commands, 1-click jump to the resource, and `Mark all seen`. | Pure state views have no temporal memory; waking a Mac or returning from an editor leaves no clue what happened 4 minutes ago. |

---

## 2. The Fresh Concept: Harbor Switchboard

Rather than a sidebar-plus-list (OrbStack / Docker Desktop), a pan/zoom topology diagram (`Chart`), or an append-only chronological feed (`Logbook`), **Harbor Switchboard** organizes the 1440 × 900 window as a **two-zone precision developer instrument**:

```
┌──────────────────────────────────────────────────────────────────────────────┐
│ Top Pulse & Omni-Find Strip (40 px): Engine rollup · Filter/⌘K · Δ · Disk · +New │
├──────────────────────────────────────────────────────────────────────────────┤
│ Conditional Fault Strip (30 px — collapses to 0 px when healthy)             │
├───────────────┬──────────────────────────────┬────────────────┬──────────────┤
│ 01 INGRESS &  │ 02 NETWORKS & CONTAINERS     │ 03 CLUSTERS &  │ 04 VOLUMES & │
│    HOST       │   (grouped by network rail:  │    MACHINES    │    IMAGES    │
│ • Ports ↗     │    default / backend / edge; │ • cluster-dev  │ • Mounted vs │
│ • Engine 1.7  │    inline port/vol/img tags, │   tree nodes   │   unused vol │
│ • Builder     │    sparklines, Logs/Shell)   │ • Linux VMs    │ • Active vs  │
│ • DNS / Reg   │                              │                │   unused img │
├───────────────┴──────────────────────────────┴────────────────┴──────────────┤
│ 24 px Seam Ribbon: Monochrome Kind Key  ⇄  Live Cross-Column Signal Trace    │
├──────────────────────────────────────────────────────────────────────────────┤
│ Docked Wide Workbench Deck (296 px — collapsible / expandable, multi-tab):   │
│   Pinned resource tabs  |  [Logs (58%)  ||  Interactive Exec Shell (42%)]    │
│   Also hosts non-overlapping Changes, Disk Cleanup, and + New (Run/Pull/Build)│
└──────────────────────────────────────────────────────────────────────────────┘
```

### Three Core Ideas That Make It Work

1. **Left-to-Right Signal Flow (Zero Page Switches, Zero Zoom Tax):**
   Every resource in Apple Container occupies its natural operational column from host edge to storage:
   - **Column 1 (`Ingress & Host`, 260 px):** Published ports (1-click front doors) and the host fabric (Engine `1.7.1`, BuildKit Builder, `*.container.local` DNS, Keychain Registries).
   - **Column 2 (`Networks & Containers`, 536 px):** Containers grouped inside dashed network rails (`default`, `backend`, `edge`) with inline micro-chips for their port, volume mounts (`rw`/`ro`), and base image, plus micro sparklines and always-visible `[Logs]`, `[Shell]`, and lifecycle buttons.
   - **Column 3 (`Clusters & Machines`, 332 px):** Kubernetes clusters rendered as double-topped chassis frames with vertical hierarchy rails connecting `control-plane` and `worker` node blades, stacked cleanly above standalone Linux VMs (`container machine`).
   - **Column 4 (`Volumes & Images`, 312 px):** Stateless storage and OCI artifacts strictly separated into *in-use / mounted* (solid outlines, protected) and *unused / reclaimable* (dashed outlines with 1-click `[Prune]`).

   At 1440 × 900, all 4 ports, 4 host components, 3 networks, 6 containers, 1 three-node cluster, 2 Linux VMs, 5 volumes, and 14 images fit above the fold at crisp 1:1 typography (10.5–12.5 px) without zooming or scrolling.

2. **Cross-Column Signal Tracing (Topology Without Spaghetti Wires):**
   Instead of drawing crossing SVG curves across 1440 px, clicking any resource in any column activates **Signal Trace**:
   - Connected resources across all four columns immediately acquire a crisp signal-orange focus edge and an explicit directional relationship pill (`ingress`, `mounts rw`, `mounted ro`, `from image`, `needs broker`, `shared store`).
   - Unrelated items softly recede (`opacity: 0.36`), making multi-hop dependencies obvious in one glance — e.g., clicking `queue-worker` on `backend` simultaneously illuminates stopped `redis` on `default` (`needs broker`), `app-config` in Column 4 (`mounts ro`), and `web-api:dev` (`from image`).
   - The 24 px seam ribbon summarizes the active trace as a single readable path (`Signal trace · postgres ← :5432 · on default · → pgdata rw · ← postgres:17`) with one click to clear or view the monochrome Kind Key.

3. **Wide Docked Workbench Deck (`Logs + Exec` Side-by-Side + Non-Overlapping Utilities):**
   - **Logs and Shell deserve horizontal width.** Putting the workbench in a docked bottom deck (inspired by Xcode / Instruments / Web Inspector, not a cramped right drawer) lets `Logs` (58% width) and interactive `Exec / Shell` (42% width) sit side-by-side at full readability while all four resource columns remain live above.
   - **Pinned resource tabs** (`queue-worker`, `worker-2`, `web-api`, `postgres`) let developers flip between two debugging streams in 1 click without losing their scroll or exec history.
   - **Utility modes (`Changes`, `Disk`, `+ New`) live in the same docked deck**, never as floating popovers blocking the Switchboard. When creating a container, you can still see every existing port and network above; when pruning unused volumes or images, you watch dashed items vanish from Column 4 live.

---

## 3. Color-Independent Resource & State Grammar

A strict design goal is that every resource kind and operational state remains unmistakable in pure grayscale (monochrome / color-blindness / dark & light appearances). Each kind combines **four orthogonal cues**: silhouette/geometry, border treatment, a unique 12 px stroke SVG icon, and a monospace micro-code.

| Resource Kind | Micro Code | Silhouette & Border Grammar | Inline Stroke Icon | Status Glyph? |
|---|---|---|---|---|
| **Container** | `CTR` | Crisp squared box (`3 px` radius); `1 px solid` when running, `1 px dashed` when stopped | Isometric 3D cube | Yes (`●` / `○` / `▲`) |
| **Published Port** | `PORT` | **D-shaped ingress plug** (`2px 999px 999px 2px` — flat left wall edge, rounded right `↗` cap), `well` fill | Arrow entering socket | No (stateless) |
| **Network** | `NET` | Dashed horizontal rail header (`border-top: 1px dashed`) + `2 px` bus-bar accent + CIDR | Bus line with 3 vertical taps | No |
| **Volume** | `VOL` | **Full capsule / stadium pill** (`999 px` radius), `well` fill; `solid` = mounted, `dashed` = unattached | Database cylinder | No (stateless) |
| **Image** | `IMG` | **Stacked double-layer card** (`2 px` radius + offset `2.5 px` back-edge shadow); `solid` = active, `dashed` = unused | Three stacked planes | No (stateless) |
| **Kubernetes Cluster** | `CLU` | Heavy chassis frame with **`2 px` solid top bar** + vertical hierarchy rail below | 3-node triangle mesh | Yes (`●` / `◆`) |
| **Cluster Node** | `NODE` | Indented tree blade with **full-height `3 px` solid left spine** (`2 px` radius) + `CP`/`WK` tag | Hexagon with inner cross | Yes (`●` / `▲`) |
| **Linux Machine** | `VM` | Standalone chassis with **`4 px double` left spine** (clearly distinct from node's solid spine & tree rail) | Terminal monitor | Yes (`●` / `○`) |
| **Builder (BuildKit)** | `BLD` | Squared utility tile with **bold `2 px` top-left corner bracket** (`2 px` radius) | Build block with inner cross | Yes (`●` / `○`) |
| **Engine** | `ENG` | Machined frame with **`2 px` solid left + right endcaps** | Silicon microchip | Yes (`●` / `○`) |
| **DNS / Registry** | `DNS` / `REG` | **`1 px dotted` outline** service chip (`3 px` radius) | Globe (`DNS`) / Key (`REG`) | No (stateless) |

**Shape-coded status glyphs** (never color alone):
- **Running / Ready (`ok`):** solid filled circle (`●`)
- **Stopped (`idle`):** hollow circle outline (`○`)
- **Crash loop / NotReady (`bad`):** sharp filled triangle (`▲`)
- **Degraded (`warn`):** filled diamond (`◆`)
- **Stateless (`volume`, `image`, `port`, `DNS`, `registry`):** no status glyph, strictly neutral surface and ink.

---

## 4. Apple Container 1.7.1 Fidelity

- **Cluster node boundaries:** `control-plane`, `worker-1`, and `worker-2` expose **only** `Logs`, `Stats`, `Inspect`, and `Shell / Exec` (matching `container cluster list --format json` and 1.7.1's hidden-node behavior). No `Start`, `Stop`, `Restart`, or `Delete` button ever appears on a cluster node, nor is an invented `cluster start` offered. Cluster-level actions are `Write kubeconfig` (`container cluster write-config`) and `Recreate cluster` (`container cluster delete` + `create`), with `--shared-image-store` explicitly surfaced.
- **Real CLI transparency:** Every Workbench header, Create preview, Disk prune tile, and Changes event displays the exact `container …` command executed by `Foundation.Process` (never shell-evaluated).
- **Host features represented accurately:** `[container.dns]` defaults (`~/.config/container/config.toml`), BuildKit VM (`builder start/stop/prune`), macOS Keychain registry logins (`ghcr.io`), virtiofs volumes (`rw`/`ro`), and Linux machines (`container machine`).

---

## 5. Key Decisions & Trade-Offs

1. **Fixed 4-column Switchboard vs. flexible pan/zoom canvas:**
   - *Decision:* Commit to a structured 4-column grid with independent per-column scrolling and cross-column highlighting instead of freeform 2D placement.
   - *Why:* Developers get crisp 1:1 text, deterministic muscle memory (ports are always top-left, storage is always right), native keyboard/VoiceOver semantics without a separate "List view" fallback, and instant 1-click row actions.
   - *Trade-off:* When a developer runs 25+ containers or 40+ images, individual columns scroll vertically rather than zooming out to a bird's-eye overview. We mitigate this with per-column status filters (`All / Up / Issues`), real-time omni-filtering (`⌘K`) across all four columns simultaneously, and compact collapsible unused-image groups (`+9 unused`).
2. **Docked bottom Workbench (`Logs + Exec` split) vs. right-hand inspector drawer:**
   - *Decision:* Place the Workbench horizontally along the bottom (`296 px` standard, toggleable to `416 px` tall or `32 px` minimized) and split `Logs` and `Exec` side-by-side by default.
   - *Why:* Real logs and shell output are horizontally wide, and keeping the Workbench docked underneath guarantees it never covers Column 4 (`Volumes & Images`) or Column 3 (`Clusters & Machines`).
   - *Trade-off:* Vertical height for the Switchboard is ~510 px in standard mode. Keeping every strip compact (28–46 px) lets all typical local stacks fit without scrolling, and the `Hide` (`Min`) deck toggle expands the Switchboard to ~790 px whenever needed.
3. **Neutral mono + surgical signal orange (dark & light):**
   - *Decision:* Strictly use the owner's neutral grey palette with signal orange (`#B23A0A` / `#FF7A50` text, `#C2410C` / `#FF6A3D` primary fill) reserved strictly for primary actions (`+ New`, urgent recovery, active submit), active Signal Trace highlights, and prompt carets (`›`). Green/amber/red appear solely on live runtime state.
   - *Contrast verification:* Every readable text token (`ink`, `secondary`, `accent`, `ok`, `warning`, `danger`, and `text on fill`) maintains `>= 5.1:1` contrast against `canvas`, `surface`, `well`, and soft tinted banners in both light and dark appearances — well above the 4.5:1 floor.
4. **Trace-on-click vs. trace-always-on:**
   - *Decision:* Initial load renders all four columns at 100% contrast (with `queue-worker` loaded in the bottom `Logs + Exec` deck and the monochrome Kind Key visible in the 24 px seam ribbon). Clicking any resource in the Switchboard activates Cross-Column Signal Tracing immediately; clicking `[Clear trace]` (or clicking the active resource again) restores full-field brightness.
   - *Why:* First-glance scanning requires every column to be equally readable; once the user focuses a specific object, dimming unrelated items turns the 4-column grid into an instant live dependency map.

---

## 6. Revision 2 (Post-Review Iteration)

Following the owner's decision to carry Switchboard forward and drop Chart and Logbook for now, Revision 2 addresses six usability, scale, and layout issues surfaced in the review screenshots:

1. **Raised type floor (`12–13 px` names, `>= 11 px` everywhere):** Removed all `9 px`, `9.5 px`, `10 px`, and `10.5 px` labels. Resource names are now `12–12.5 px` monospace (`13 px` in the Workbench header) and every tag, chip, column header, and secondary readout is `>= 11 px` while preserving thin `1 px` rules and compact height. Structural lines and graphic borders use `--wire` (`#6E6E76` dark / `#787875` light), guaranteeing `>= 3.4:1` contrast against canvas, surface, and well in both modes alongside `>= 5.1:1` text contrast.
2. **One primary action per row; secondary actions on hover/focus/selection:** Each row shows only the single most useful action for its state at rest (e.g. `Restart` for a crashed container, `:port ↗` D-plug for a running web container, `Start` for a stopped container, `Logs` for internal workers and cluster nodes, `Shell` for a running VM, `Prune` for unused volumes/images). `Logs`, `Shell`, `Stop`, `Files`, `Run`, and `Recreate` reveal cleanly on `:hover`, `:focus-within`, or selection (`.is-sel`) via CSS, drastically cutting resting noise across 30 rows.
3. **Removed the mixed Ingress & Host column:** Folded Engine (`1.7.1`), Builder (`BLD`), DNS (`DNS`), and Registries (`REG`) into a compact segmented Host bar in the top header backed by a toggleable **Host Fabric popover** (preserving each host resource's distinct non-color silhouette and actions). Dropped the redundant separate Ports column because published ports now serve directly as the 1-click D-plug primary action on their container rows, plus a `Ports` filter in Column 01 surfaces all port-publishing workloads in 1 click.
4. **30-container scale, collapsible columns, and `1280 × 800` + `1440 × 900` fluidity:** Replaced the fixed 4-column pixel grid with a fluid 3-column flex Switchboard (`01 Networks & Containers`, `02 Clusters & VMs`, `03 Volumes & Images`) with independent vertical scrolling, collapsible `38 px` side rails (`«`/`»`), collapsible per-network rails (`▾`/`▸`), and 30 realistic containers across 4 networks (`default`, `backend`, `edge`, `observability`) plus 7 volumes and 9 image entries. Fits `1280 × 800` and `1440 × 900` with zero horizontal scroll (`height: 100vh; max-height: 900px;`).
5. **Merged Logbook's command bar & "since your last visit" change marker:** Typing natural or CLI commands into `⌘K` (such as `run nginx on 8080`, `logs queue-worker`, `pull alpine`, `shell web-api`, `start redis`, `system df`, or raw `container …`) resolves to a runnable card showing the exact `$ container …` invocation (plus a `⌘K` starter menu and a 1.7.1 safety guard when attempting invalid lifecycle commands on cluster nodes). The `Since 13:40` Changes view brings over Logbook's `NEW` pills, `EARLIER · BEFORE YOUR LAST VISIT (13:40)` divider, `Run again` buttons, and `Mark all seen`.
6. **Fixed three layout bugs:**
   - *New form overflow & missing fields:* Switched from `%` columns + pixel gap (which overflowed horizontally by `gap`) to `minmax(0, 1.7fr) minmax(0, 1fr)` grids with wrapped CLI previews, and added **Volume mount (`name:/path:mode`)**, **CPU / Memory limits (`--cpus`, `--memory`)**, and **Environment variables (`-e`, masked by default on Overview with Show/Hide)**.
   - *Trace labels covering names:* Moved `↳ <relation>` Signal Trace badges into their own dedicated non-overlapping row beneath the resource name so names are never squeezed or covered when tracing.
   - *Toast covering the trace bar:* Mounted the dismissible status toast inside `<main>` (`bottom: 10px; right: 14px`), structurally above the 29 px Trace/Shape bar across all deck heights (`Min`, `Std`, `Tall`) and window sizes.

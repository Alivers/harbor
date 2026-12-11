# Harbor redesign concepts (temporary)

Interactive web mock-ups of two redesign directions for the Harbor app, used only to compare ideas before changing the SwiftUI app. This folder is temporary and will be removed before anything merges into `main`.

- `Logbook.dc.html` (direction B, "Logbook"): a command-first timeline. Every action and its result becomes a live card that shows the exact `container` command (Run again). A pinned shelf of live objects sits at the top, a command bar at the bottom, and filters (Everything / Containers / Clusters / Images / Needs attention) in between.
- `Chart.dc.html` (direction A, "Chart"): one zoomable map instead of pages. Zones (engine and machines, each network, the Kubernetes cluster, images and volumes) hold small chips for ports, containers, volumes, images and nodes, joined by thin wires. Three zoom levels (Overview / Region / Detail), a search box that flies the camera to a result, a minimap, a List view for accessibility, and a slim inspector with the workbench tabs (Overview, Logs, Stats, Files, Inspect) and an exec line.

## The owner's feedback so far

- They do not want a conventional OrbStack-style layout (sidebar plus list); they find it boring. Be divergent and bold, but UI and UX quality must stay high: usability, clarity, polish, accessibility.
- The first version of A was rejected as "all big blocks, rough, worse than the current app". They like the current app's fine, compact texture: small chips, thin wires, monospace names, small but readable type. Avoid chunky boxes, big cards and oversized type.
- B's first app palette (indigo on cool blue-grey with five saturated status colors) was disliked. They chose "mono with a signal orange": neutral greys with no blue tint, orange as the only accent, green/amber/red only for state, networks and volumes neutral. Both light and dark must work.

Palette tokens (light / dark): canvas `#F5F5F4` / `#0E0E0F`, surface `#FFFFFF` / `#19191B`, well `#EFEFEE` / `#121213`, hover `#E7E7E5` / `#2A2A2E`, border `#DDDDDA` / `#303034`, divider `#E8E8E6` / `#26262A`, ink `#18181B` / `#EDEDED`, secondary `#52525B` / `#A8A8AD`, accent `#B23A0A` / `#FF7A50`, primary fill `#C2410C` / `#FF6A3D`, text on fill `#FFFFFF` / `#1A0A04`, ok `#166534` / `#4ADE80`, warning `#854D0E` / `#FACC15`, danger `#B91C1C` / `#F87171`. Text contrast must stay at least 4.5:1.

## File format (keep it, or the files will not render)

Each file is one self-contained "Design Component" page rendered in a sandboxed canvas viewer:

- Keep `<script src="./support.js"></script>` in `<head>` exactly, the `<x-dc>` wrapper, the `<helmet>` block (fonts and a few base styles only) and the `<script type="text/x-dc" data-dc-script>` block with `class Component extends DCLogic` (plain JavaScript, no imports).
- `{{ path }}` holes are dotted lookups only, never expressions: compute values in `renderVals()` and expose them by name. Handlers are functions returned from `renderVals()` and bound as `onClick="{{ fn }}"`. Loops are `<sc-for list="{{ items }}" as="item" hint-placeholder-count="3">`, conditionals `<sc-if value="{{ cond }}" hint-placeholder-val="{{ true }}">`.
- All UI is markup, never built from script (`innerHTML`, `appendChild`). No global keydown handlers, no network requests other than the Google Fonts link, no iframes, no emoji icons (inline stroke SVG instead).
- Use real `<button>` / `<input>` + `<label>` elements, `aria-label` on icon-only buttons, close every element and quote every attribute.
- Each frame is a 1440 x 900 desktop app window.

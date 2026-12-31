<h1 align="center">
  <img src="assets/AppIcon.png" width="96" alt="Plexus" align="absmiddle">
  Plexus
</h1>

Plexus is a Kubernetes workspace inspired by [Infra](https://infra.app/), designed for macOS, Windows, and Linux. It connects to real clusters through your kubeconfig and `kubectl`: browse workloads across all namespaces, inspect resources with live metrics, logs, events, and YAML, open a shell or edit YAML in an embedded terminal, scale workloads, forward ports, and manage merged kubeconfig files from Settings. A fully offline demo cluster is included for exploring without a cluster.

## Features

- **Command palette** — press `⌘K` to search namespaces, resources, screens, and settings, or `⌘P` to switch clusters, then move with ↑/↓ and jump there with Enter.
- **Sortable, resizable workspace** — click any table header to sort ascending or descending, drag column separators or the sidebar edge, and keep the layout between launches.
- **Live cluster inventory** — watch-driven updates for built-in Kubernetes resources, Secrets metadata only, and listable namespaced CRDs, with status inference and graceful RBAC fallbacks.
- **Resource detail pages** — Overview, Logs, Events, and YAML tabs with nested Pod detail, labels/annotations, bound Services/Ingresses/Config Maps/PVCs, and pod/container tables.
- **Streaming logs** — persistent `kubectl logs --follow` tailing with timestamps stripped for display, automatic reconnect with `--since-time`, overlap dedupe, search, selection, and copy.
- **Live metrics** — CPU and memory sampled from `metrics-server` every 5 seconds, updating Browse, utilization, overview, and open Pod container rows independently of inventory changes.
- **Embedded terminal drawer** — Open Shell and Edit YAML run in a bottom-third tabbed terminal with copy/paste, scrollback, links, minimize/maximize, and drag-free tab switching.
- **Kubernetes actions** — restart, trigger CronJobs, scale Deployments/StatefulSets/ReplicaSets, delete resources with confirmation, and port-forward Pods/Services/workloads with a sidebar manager.
- **Utilization dashboard** — CPU, memory, pod allocation, node readiness, namespace usage, and cluster health cards for live and demo clusters.
- **Merged kubeconfigs and Settings** — press `⌘,` to add, remove, and drag-reorder kubeconfig files merged in order via `$KUBECONFIG`, choose a custom kubectl binary or use the bundled one, and configure Appearance, Shortcuts, and About.
- **Bundled kubectl** — `Plexus.app` ships a pinned kubectl binary as a fallback, with a Settings → kubectl override and `PLEXUS_KUBECTL` environment precedence.
- **Resilient live workspace** — connection-loss detection with retry banner, detached background refreshes, connecting loader, context switching, and local settings persistence.
- **Self-update** — GitHub Releases checks with an in-app Update button for packaged builds.
- **Native details** — bundled OpenMono mono typeface, Lucide vector icons, selectable text, and zoom controls.

## Screenshots

<p align="center">
  <img src="docs/browse.png" alt="Browse resources with sortable columns and resizable sidebar" width="100%" />
</p>

<p align="center">
  <img src="docs/palette.png" alt="Command palette searching namespaces, resources, and screens" width="49%" />
  <img src="docs/terminal.png" alt="Embedded terminal drawer" width="49%" />
</p>

<p align="center">
  <img src="docs/detail.png" alt="Resource detail overview with utilization and related resources" width="49%" />
  <img src="docs/logs.png" alt="Streaming resource logs" width="49%" />
</p>

<p align="center">
  <img src="docs/utilization.png" alt="Cluster utilization dashboard" width="49%" />
  <img src="docs/settings.png" alt="Merged kubeconfig settings" width="49%" />
</p>

*Previews rendered headlessly against the built-in demo cluster.*

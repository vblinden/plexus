<table>
  <tr>
    <td width="144" valign="middle">
      <img src="assets/AppIcon.png" width="128" height="128" alt="Plexus app icon" />
    </td>
    <td valign="middle">
      <h1>Plexus</h1>
      <p><strong>A native macOS Kubernetes workspace inspired by <a href="https://infra.app/">Infra</a>.</strong></p>
      <p>Plexus connects to real clusters through your kubeconfig and <code>kubectl</code>. Browse workloads across all namespaces, inspect resources with live metrics, logs, events, and YAML, open a shell or edit YAML in an embedded terminal, scale workloads, forward ports, and manage merged kubeconfig files from Settings. A fully offline demo cluster is included for exploring without a cluster.</p>
    </td>
  </tr>
</table>

## Features

- **Live cluster inventory** — watch-driven updates for built-in Kubernetes resources, Secrets metadata only, and listable namespaced CRDs, with status inference and graceful RBAC fallbacks.
- **Resource detail pages** — Overview, Logs, Events, and YAML tabs with nested Pod detail, labels/annotations, bound Services/Ingresses/Config Maps/PVCs, and pod/container tables.
- **Streaming logs** — persistent `kubectl logs --follow` tailing with timestamps stripped for display, automatic reconnect with `--since-time`, overlap dedupe, search, selection, and copy.
- **Live metrics** — CPU and memory sampled from `metrics-server` every 5 seconds, updating Browse, utilization, overview, and open Pod container rows independently of inventory changes.
- **Embedded terminal drawer** — Open Shell and Edit YAML run in a bottom-third tabbed terminal with copy/paste, scrollback, links, minimize/maximize, and drag-free tab switching.
- **Kubernetes actions** — restart, trigger CronJobs, scale Deployments/StatefulSets/ReplicaSets, delete resources with confirmation, and port-forward Pods/Services/workloads with a sidebar manager.
- **Utilization dashboard** — CPU, memory, pod allocation, node readiness, namespace usage, and cluster health cards for live and demo clusters.
- **Merged kubeconfigs and Settings** — press `⌘,` to add, remove, and drag-reorder kubeconfig files merged in order via `$KUBECONFIG`, plus Appearance, Shortcuts, and About sections.
- **Resilient live workspace** — connection-loss detection with retry banner, detached background refreshes, connecting loader, context switching, and local settings persistence.
- **Self-update** — GitHub Releases checks with an in-app Update button for packaged builds.
- **Native details** — bundled OpenMono mono typeface, Lucide vector icons, selectable text, zoom controls, and resizable remembered table columns.

## Screenshots

| Browse | Resource detail | Logs | Utilization |
| :---: | :---: | :---: | :---: |
| <img src="docs/browse.png" alt="Browse resources" width="100%" /> | <img src="docs/detail.png" alt="Resource detail" width="100%" /> | <img src="docs/logs.png" alt="Live logs" width="100%" /> | <img src="docs/utilization.png" alt="Cluster utilization" width="100%" /> |

*Previews rendered headlessly against a local sample cluster; native traffic lights sit in the empty top-left strip at runtime.*

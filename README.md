<p align="center">
  <img src="assets/AppIcon.png" width="128" height="128" alt="Plexus app icon" />
</p>

<h1 align="center">Plexus</h1>

A native macOS Kubernetes workspace written in [Blood](https://blood-lang.org/) with [`blood/ui`](https://github.com/anomalyco/blood/tree/main/pkg/ui), inspired by [Infra](https://infra.app/).

Plexus connects to real clusters through your kubeconfig and `kubectl`. Browse workloads across all namespaces, inspect resources with live metrics, logs, events, and YAML, open a shell or edit YAML in an embedded terminal, scale workloads, forward ports, and manage merged kubeconfig files from Settings. A fully offline demo cluster is included for exploring without a cluster.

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

## Quick start

1. Click **Choose kubeconfig…** and pick one or more kubeconfig files (usually `~/.kube/config`). Files are merged in order through `$KUBECONFIG`.
2. Pick a context and click **Connect cluster** (or press Enter).
3. Plexus remembers the kubeconfig list, context, zoom, window size, and table column widths in `~/Library/Application Support/Plexus/settings.json`.
4. Click **Explore demo cluster** on the welcome screen to try Plexus offline with a synthesized `demo` cluster.

## Requirements

- macOS 15+ on Apple silicon
- [Blood](https://blood-lang.org/) `0.0.28`
- Xcode Command Line Tools 16.3+
- `kubectl` 1.19+ on `PATH` (or `PLEXUS_KUBECTL`)
- A kubeconfig with at least one reachable context
- Optional: `metrics-server` for live CPU/memory usage
- Bundled OpenMono Regular (`assets/fonts/`, SIL OFL 1.1) and Lucide-derived icons (`assets/icons/`, ISC)

## Run, build, and test

```sh
# Run the desktop app
blood run

# Launch straight into the bundled demo workspace
./build/plexus --demo

# Seed a local OrbStack cluster with the live demo resources
scripts/seed-orbstack-demo.sh

# Run all 118 unit and headless UI tests
blood test

# Build the binary
blood build -o build/plexus

# Finish-gate checks
blood check
blood lint
```

Useful shortcuts: `⌘,` Settings, `⌘F` find/search, `⌘R` refresh cluster data, `⌘+` / `⌘=` zoom in, `⌘-` zoom out, `⌘0` reset zoom, `Esc` close menus/back, `Enter` connect in onboarding.

## How Plexus talks to Kubernetes

Plexus shells out to `kubectl` with `$KUBECONFIG` set to the configured colon-separated file list and `--context <name>`. Exec credential plugins, cloud SSO, OIDC, client certificates, and proxies in your kubeconfig keep working.

<details>
<summary>Commands Plexus may run</summary>

```sh
kubectl config view -o json
kubectl api-resources --verbs=list --namespaced -o name
kubectl get nodes,namespaces -o json
kubectl get cronjobs,jobs,deployments,statefulsets,daemonsets,replicasets,pods,services,ingresses,configmaps,serviceaccounts,persistentvolumeclaims,horizontalpodautoscalers,networkpolicies,poddisruptionbudgets,limitranges,resourcequotas,roles,rolebindings --all-namespaces -o json
kubectl get secrets --all-namespaces -o custom-columns=NAMESPACE:.metadata.namespace,NAME:.metadata.name,TYPE:.type,CREATED:.metadata.creationTimestamp --no-headers=true
kubectl get <custom-resource>.<group> --all-namespaces -o json
kubectl get --raw /apis/metrics.k8s.io/v1beta1/pods
kubectl get --raw /apis/metrics.k8s.io/v1beta1/namespaces/<ns>/pods/<pod>
kubectl get --raw /version
kubectl get <resource>/<name> -n <namespace> -o json
kubectl get <resource>/<name> -n <namespace> -o yaml
kubectl get services,ingresses,configmaps,persistentvolumeclaims -n <namespace> -o json
kubectl get events -n <namespace> -o json
kubectl logs -n <namespace> -l <selector> --all-containers=true --prefix=true --tail=500 --follow=true
kubectl logs pod/<name> -n <namespace> --all-containers=true --prefix=true --tail=500 --follow=true
kubectl rollout restart deployment/<name> -n <namespace>
kubectl scale deployment/<name> --replicas=<n> -n <namespace>
kubectl create job <name>-manual-<timestamp> --from=cronjob/<name> -n <namespace>
kubectl port-forward service/<name> -n <namespace> <local>:<remote> --address=127.0.0.1
kubectl delete pod/<name> -n <namespace> --wait=false
kubectl delete <resource>/<name> -n <namespace> --ignore-not-found
```

Open Shell and Edit YAML run inside the embedded terminal:

```sh
KUBECONFIG=<paths> kubectl --context <name> exec -it <pod> -n <namespace> -- sh
KUBECONFIG=<paths> kubectl --context <name> edit <resource>/<name> -n <namespace>
```

</details>

**Credentials stay in your kubeconfig.** Plexus never copies tokens, client keys, or exec plugin config into its own settings. `settings.json` contains only the kubeconfig file list (the legacy `kubeconfig` field mirrors the first path), selected context name, UI zoom, window size, and table column widths. `kubectl config view` redacts secrets before Plexus parses it, and Secrets are listed from metadata only.

Environment overrides:

- `PLEXUS_KUBECTL` — path or name of the `kubectl` binary.
- `PLEXUS_SETTINGS_DIR` — override the folder for `settings.json` and detached job/clipboard temp files.
- `PLEXUS_MONO_FONT` — override the OpenMono font file path.

## Releases and updates

Push a version tag such as `v0.2.1` to run `.github/workflows/release.yml`. The workflow runs `blood check`, `blood lint`, and `blood test`, stamps `src/version.blood` from the tag, builds the ad-hoc-signed `Plexus.app` with its icon and bundled OpenMono font, and publishes `Plexus.app.zip` and `Plexus.dmg` to GitHub Releases.

Packaged copies check `https://api.github.com/repos/vblinden/plexus/releases/latest` at launch and every six hours, surfacing an **Update to vX.Y.Z** button at the top-right when a newer release exists.

## Project layout

| Path | Purpose |
| --- | --- |
| `package.blood` / `package.lock` | Pinned Blood dependencies: `ui`, `ui.app`, `ui.desktop`, `ui.terminal`, `pty`, `http`, `tls` |
| `src/data.blood` | Resource/Cluster model, demo inventory, filtering, sorting, demo usage aggregation |
| `src/live.blood` | kubectl runner, kubeconfig parsing/persistence, live inventory/metrics/CRD parsing, detail/logs/events/YAML parsing, terminal helpers, actions, settings, font resolution |
| `src/terminal.blood` | Host-event bridge and helpers for the embedded `ui.terminal` pane |
| `src/update.blood` | GitHub Releases check, version comparison, release asset picker, update worker, bundle installer |
| `src/version.blood` | Current Plexus release version, stamped from git tags |
| `src/main.blood` | App state, onboarding, workspace views, detail pages/tabs, overlays, I/O wiring, entry point |
| `src/main_tests.blood` | State, onboarding, navigation, detail UI, settings, actions, and headless UI interaction tests |
| `src/live_tests.blood` | Kubernetes parsing, metrics, kubeconfigs, CRDs, port-forward/scale helpers, settings, quote/command tests |
| `src/update_tests.blood` | Version comparison, release asset selection, GitHub parsing, install guardrails |
| `assets/AppIcon.icns` / `assets/AppIcon.png` | macOS app icon and 1024px master artwork |
| `assets/fonts/` | Bundled OpenMono Regular and SIL Open Font License 1.1 |
| `assets/icons/` | Lucide ISC license notice |
| `src/icons.blood` | Lucide vector path data and native canvas painter |
| `docs/` | Rendered previews of onboarding, browse, detail pages, logs, YAML, events, Pod context menu, context picker, and utilization |
| `.github/workflows/release.yml` | Tag-triggered macOS app build and GitHub Release publishing |
| `scripts/demo/orbstack-demo.yaml` | Demo namespaces, workloads, service, ingress, config, cronjob, job, and database for OrbStack |
| `scripts/seed-orbstack-demo.sh` | Starts OrbStack Kubernetes, applies the demo manifest, and installs metrics-server |

## Current limits and next steps

- **Line-level selection** — log and YAML copying selects whole rows (click or Shift-click); partial character selection inside a row is not available yet.
- **Single terminal drawer** — Open Shell and Edit YAML share one tabbed bottom drawer; split panes and tab drag-reordering are not available yet.
- **Generic CRD detail** — listable namespaced CRDs appear in All Resources with generic labels/annotations, Events, YAML/Edit, and Delete, but there are no controller-specific cards/tables for custom schemas yet. Cluster-scoped CRDs are not listed, Secrets remain metadata-only, and CRD inventory refreshes with snapshot resyncs or `⌘R`.
- **Port forwards do not auto-reconnect** — forwards stop when a target pod disappears or Plexus exits and are not re-established automatically after pod restart.
- **Live cards have no history** — Utilization shows current snapshots; time-series charts remain a demo-mode feature until metrics history is collected.
- **Self-update requires the packaged app** — raw `build/plexus` binaries can check for updates, but installing requires running the packaged `Plexus.app`.

Natural next steps: CRD-specific detail views, port-forward auto-reconnect, metrics history for live utilization charts, terminal split panes and tab reordering, and a manual update-check control.

# Plexus

A native macOS Kubernetes workspace written in [Blood](https://blood-lang.org/) with [`blood/ui`](https://github.com/anomalyco/blood/tree/main/pkg/ui), inspired by [Infra](https://infra.app/).

Plexus connects to real clusters through your kubeconfig and `kubectl`. On first launch you pick a kubeconfig, choose a context, and Plexus remembers both for next time. Clicking a resource opens a full detail page with **Overview**, **Logs**, **Events**, and **YAML** tabs; Pods drill into their own nested detail page. Detail and tab fetches run as background `kubectl` jobs so the window stays responsive while data loads. Monospaced details (logs, YAML, labels, ports, image names) use the bundled [OpenMono](https://openmono.com/) typeface, and all UI icons are [Lucide](https://lucide.dev/) vectors.

![Connect your first cluster](docs/onboarding.png)

## First launch

1. Click **Choose kubeconfig…** and pick any kubeconfig file (usually `~/.kube/config`).
2. Plexus lists the contexts in that file. Pick one and click **Connect cluster** (or press Enter).
3. Once the connection succeeds, Plexus writes the kubeconfig path, context name, UI zoom level, window size, and table column widths to `~/Library/Application Support/Plexus/settings.json`.
4. Next launch reads that setting and opens straight into the workspace once the connection finishes. While Plexus is still connecting, the window shows a spinner and the target context instead of hanging invisibly. If the kubeconfig moved or the cluster is unreachable, onboarding opens with the error and a retry path instead of failing silently.

There is also **Explore demo cluster** on the welcome step if you want to look around without a cluster. The demo is not persisted and includes synthesized overview, logs, YAML, and container data so every detail tab can be explored offline. Its single cluster is named **demo** and mirrors the seeded OrbStack demo inventory (`shop` and `data` namespaces with `web`, `broken`, `migrate-ok`, `nightly`, and `db`).

| Choose a context | Live Browse |
| --- | --- |
| ![Choose a context](docs/onboarding-contexts.png) | ![Live Browse](docs/browse.png) |

*Previews above were rendered headlessly against a local sample cluster; native traffic lights sit in the empty top-left strip at runtime.*

## Resource details

Click any application or resource row to replace the list with a full resource page:

- **Header** — resource name, kind, health status, pod count, detail actions menu, and back/forward history. `Esc` or the back button returns to the previous page; forward restores a detail you backed out of.
- **Overview tab** — Overview card (kind, namespace, age, images; Pods also show Node and Owner), live **Utilization** card (CPU/Memory usage vs. cluster capacity, requested, and limits), workload **Pods** table or Pod **Containers** table, **Details** labels/annotations chips, and bound **Services**, **Ingresses**, **Config Maps** (with key/value data), and **Persistent Volume Claims** for workloads.
- **Nested Pod detail** — clicking a Pod row opens that Pod's detail page stacked on top of its workload. Back returns to the workload detail, then to the list.
- **Pod context menu** — right-click a Pod row (or click its `•••` button) for exactly **Open Shell**, **View logs**, and **Delete**. Right-click opens the menu at the cursor and clamps it inside the window.
- **Logs tab** — fetches logs asynchronously on demand, with a pod picker (All pods or one pod), fast search filtering, colored per-pod prefixes, and larger OpenMono lines. Log rendering is virtualized: long lines are wrapped into cached fixed-height visual rows and only the visible window is emitted to the GPU, so scrolling stays responsive even with thousands of lines. In live mode the visible Logs tab opens a persistent streaming `kubectl logs --follow=true --tail=500` process and tails its output file every 200 ms, appending new lines without re-fetching the whole buffer. If the stream ends or fails it reconnects automatically with backoff, deduplicating the overlapping tail against what is already on screen; the stream stops as soon as you leave the tab or detail page. Logs auto-scroll to the bottom and follow by default; scrolling up pauses follow and shows a **Follow logs** button in the bottom-right corner to jump back and resume. Drag across lines (or Shift-click) to select a range, use **Select all** / `⌘A` to select every visible line, then `⌘C` or Copy to copy the selection; with nothing selected, Copy copies all visible logs.
- **Logs only where logs exist** — Secrets, ConfigMaps, Services, PVCs, and other non-pod-log resources omit the Logs pill and cannot switch to the Logs tab; Overview, Events, and YAML stay available.
- **Events tab** — lists namespaced events for the resource and its Pods, or shows a centered `No recent events` empty state.
- **YAML tab** — line-numbered, syntax-colored OpenMono YAML from the cluster, with search filtering, click/Shift-click line selection, a Copy button (`⌘C` copies selected lines or all YAML), and an **Edit** button that opens `kubectl edit` in Terminal.
- **Connecting loader** — startup reconnect, onboarding **Connect cluster**, and context switches run the cluster snapshot as a detached background job while an animated spinner shows the target context. A **Go to context picker** button (or `Esc`) cancels the wait and opens the picker immediately; timeout or failure also returns there with the error.
- **Responsive detail loading** — opening a Pod or workload and switching tabs spawns detached background `kubectl` jobs and polls their output, so clicks update the UI immediately with loading states instead of freezing the window.
- **Background update work** — GitHub release checks and update downloads run on a dedicated background worker, so the workspace never waits on the network or on unpacking an update.
- **Zoom** — `⌘+` / `⌘=` zoom in, `⌘-` zoom out, and `⌘0` resets the UI scale (75%–160%) without restarting Plexus. The chosen zoom is saved to settings and restored on every launch, including demo and onboarding.
- **Resizable table and remembered window** — Browse columns scale with the window width, and dragging any header divider resizes the column pair (with a resize cursor). When a namespace is selected in the sidebar, the redundant Namespace column is hidden and its width is redistributed across the remaining columns; selecting all namespaces brings it back. Column widths and window size are saved to settings and restored on the next launch.
- **Live polling and connection loss** — in the workspace, Plexus re-fetches the cluster snapshot in the background every 5 seconds, updating Browse, Utilization, and the open resource Overview (so new pods/containers, restarts, and status changes appear without pressing refresh). A stalled request is treated as disconnected after 5 seconds (poll jobs use a 5-second request timeout and a watchdog). If a poll fails, the last known data stays on screen, the top-left cluster picker switches to red **Disconnected** with the error shown underneath and in the picker menu, a toast notification reports the failure, and a persistent banner offers **Retry now** while polling retries every 5 seconds until the cluster reconnects and the picker returns to **Connected**.
- **Selectable text** — headings, resource titles, labels, detail values, chips, notices, and other static UI text are selectable with the mouse (drag to highlight a portion) and copy with `⌘C`. Logs and YAML keep their line/range selection and copy behavior.
- **Terminal-backed actions** — Open Shell launches an interactive `kubectl exec` session in macOS Terminal; Edit YAML launches `kubectl edit`. Plexus generates a small `.command` script under `<settings dir>/shells/` with the kubeconfig path, context, and command, then hands it to Terminal.
- **Self-update via GitHub Releases** — on launch (and every six hours while Plexus stays open), a background worker checks the latest release at `https://github.com/vblinden/plexus`. When a newer version is available, an **Update to vX.Y.Z** button appears at the top-right of the workspace. Clicking it downloads `Plexus.app.zip`, unpacks and validates the bundle, then a detached helper waits for Plexus to quit, swaps the app, and reopens the new version. The automatic check stays quiet if GitHub cannot be reached; download and install failures show a toast and leave the button available to retry. In-place installation requires running the packaged `Plexus.app`.

| Deployment detail | Pod detail |
| --- | --- |
| ![Deployment detail](docs/detail.png) | ![Pod detail](docs/detail-pod.png) |
| Logs | YAML |
| ![Logs](docs/logs.png) | ![YAML](docs/yaml.png) |
| Events | Pod context menu |
| ![Events](docs/events.png) | ![Pod context menu](docs/context-menu.png) |

## What works with a real cluster

- **Kubeconfig discovery** — runs `kubectl --kubeconfig <path> config view -o json` and lists every context with its cluster, server, and default namespace.
- **Live inventory** — one `kubectl get` call loads CronJobs, Jobs, Deployments, StatefulSets, DaemonSets, Pods, Services, Ingresses, ConfigMaps, and ServiceAccounts across all namespaces. Nodes and namespaces are loaded separately and degrade gracefully when RBAC is limited. A detached background snapshot job repeats every 5 seconds and updates the workspace in place.
- **Status inference** — Deployment availability/rollouts, StatefulSet revisions, DaemonSet readiness, Job completion/failure reasons, CronJob activity/suspension, Pod waiting reasons (CrashLoopBackOff, ImagePullBackOff, etc.), Service types, and Ingress addresses all inform the status column and sorting.
- **Metrics** — Pod usage comes from `metrics-server`, both for the inventory snapshot and per-Pod container rows inside Pod detail; if metrics-server is absent, the UI still works and marks metrics as unavailable.
- **Live Utilization** — CPU and memory come from real pod usage against node allocatable capacity, pod allocation from node pod capacity, pod counts from live Pod objects, and namespace rows from real per-namespace totals. Live cards show the current level plainly instead of inventing history.
- **Context switching** — the sidebar header lists all contexts in the chosen kubeconfig. Switching saves the new context after a successful connection.
- **Quiet namespaces** — default Kubernetes/plumbing namespaces (`default`, `kube-public`, `kube-node-lease`, `local`, Rancher dashboard/impersonation namespaces) and namespaces with no workloads are dimmed and sorted to the bottom of the sidebar while still remaining selectable.
- **Resource actions** — from the detail page's `•••` menu (with confirmation where needed):
  - Deployment / StatefulSet / DaemonSet → `kubectl rollout restart` (Restart)
  - CronJob → `kubectl create job --from=cronjob/<name>` (Trigger now)
  - Pod → `Open Shell` (Terminal `kubectl exec`), `View logs`, or `Delete` (`kubectl delete pod`; controller recreates it)
  - Any listed object → `kubectl delete <kind>/<name>` with a confirmation dialog
  - Actions run as detached background kubectl jobs so the UI never waits on the cluster. Deleting a resource is accepted immediately (the row disappears and its detail closes if open), then the background job confirms the delete and pulls a fresh snapshot; failures restore the resource on the next pull and report the kubectl error. Restarts are backgrounded the same way.
- **Refresh and change kubeconfig** — the cluster picker has **Refresh cluster data** (`⌘R`) and **Change kubeconfig…**. Cancelling a kubeconfig change returns to the live workspace untouched.
- **Search, namespace filters, history, and the demo mode** continue to work as before.

| Live cluster picker | Live utilization |
| --- | --- |
| ![Live cluster picker](docs/clusters.png) | ![Live utilization](docs/utilization.png) |

## How Plexus talks to Kubernetes

Plexus shells out to `kubectl`; it does not reimplement authentication. That means exec credential plugins, cloud SSO, OIDC, client certificates, and proxies configured in your kubeconfig keep working.

Commands it may run with `--kubeconfig <path> --context <name>`:

```sh
kubectl config view -o json
kubectl get nodes,namespaces -o json
kubectl get cronjobs,jobs,deployments,statefulsets,daemonsets,replicasets,pods,services,ingresses,configmaps,serviceaccounts,persistentvolumeclaims,horizontalpodautoscalers,networkpolicies,poddisruptionbudgets,limitranges,resourcequotas,roles,rolebindings --all-namespaces -o json
kubectl get secrets --all-namespaces -o custom-columns=NAMESPACE:.metadata.namespace,NAME:.metadata.name,TYPE:.type,CREATED:.metadata.creationTimestamp --no-headers=true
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
kubectl create job <name>-manual-<timestamp> --from=cronjob/<name> -n <namespace>
kubectl delete pod/<name> -n <namespace> --wait=false
kubectl delete <resource>/<name> -n <namespace> --ignore-not-found
```

When you choose **Open Shell** or **Edit YAML**, Plexus writes a `.command` script and opens it in Terminal, which runs:

```sh
kubectl --kubeconfig <path> --context <name> exec -it <pod> -n <namespace> -- sh
kubectl --kubeconfig <path> --context <name> edit <resource>/<name> -n <namespace>
```

**Credentials stay in your kubeconfig.** Plexus never copies tokens, client keys, or exec plugin config into its own settings. `settings.json` contains only the kubeconfig path, selected context name, UI zoom level, window size, and table column widths; generated Terminal scripts contain only the kubeconfig path, context, and that one command. `kubectl config view` redacts secrets before Plexus parses it.

Environment overrides:

- `PLEXUS_KUBECTL` — path or name of the `kubectl` binary (default `kubectl` on `PATH`).
- `PLEXUS_SETTINGS_DIR` — override the folder holding `settings.json` and generated `shells/` scripts (useful for testing or portable setups).
- `PLEXUS_MONO_FONT` — override the OpenMono font file path; otherwise Plexus looks for `assets/fonts/OpenMono-Regular.ttf` relative to the working directory, then falls back to the installed `OpenMono` family and finally the system mono face.

## Requirements

- macOS 15+ on Apple silicon
- [Blood](https://blood-lang.org/) `0.0.28` (built and tested with this version)
- Xcode Command Line Tools 16.3+
- `kubectl` 1.19+ on `PATH` (or `PLEXUS_KUBECTL`)
- A kubeconfig with at least one reachable context
- Optional: `metrics-server` in the cluster for CPU/memory usage
- Terminal.app for **Open Shell** and **Edit YAML**
- OpenMono Regular is bundled with the app in `assets/fonts/` under the SIL Open Font License 1.1 (`assets/fonts/OFL.txt`); no system font install is needed when running from the repository
- Icons are derived from Lucide vectors under the ISC License (`assets/icons/LICENSE`) and drawn natively with the UI vector canvas
- macOS system clipboard (`pbcopy`) for copying logs/YAML

## Run, build, and test

```sh
# Run the desktop app
blood run

# Launch straight into the built-in demo workspace
./build/plexus --demo

# Start OrbStack Kubernetes and seed it with the live demo resources
scripts/seed-orbstack-demo.sh

# Run all 89 unit and headless UI tests
blood test

# Build a binary
blood build -o build/plexus
./build/plexus

# Render the first frame to a PNG without opening a window
./build/plexus --headless-render docs/onboarding.png --frames 2

# Finish-gate checks
blood check
blood lint
```

Useful shortcuts: `⌘F` find on the current screen (opens the top-right find box and highlights matches; on Browse it focuses the table search box, and on Logs/YAML it focuses the tab search), `⌘R` refresh cluster data (or reload demo data), `⌘+` / `⌘=` zoom in, `⌘-` zoom out, `⌘0` reset zoom, `Esc` close menus / go back from a detail page / go back in onboarding, `Enter` connect in onboarding step two.

## Releasing and updates

Push a version tag such as `v0.2.1` to run `.github/workflows/release.yml`. The workflow runs `blood check`, `blood lint`, and `blood test`, stamps `src/version.blood` from the tag, builds the ad-hoc-signed `Plexus.app` with its Dock icon and bundled OpenMono font, and publishes `Plexus.app.zip` and `Plexus.dmg` to GitHub Releases.

Installed copies of `Plexus.app` check `https://api.github.com/repos/vblinden/plexus/releases/latest` and offer the update through the top-right **Update to vX.Y.Z** button as soon as a newer tag is published. The updater expects the release asset to be named `Plexus.app.zip`.

## Project layout

| Path | Purpose |
| --- | --- |
| `package.blood` / `package.lock` | Pinned Blood dependencies: `ui`, `ui.app`, `ui.desktop`, `http`, `tls` |
| `src/data.blood` | Resource/Cluster model, demo inventory, filtering, sorting, demo usage aggregation |
| `src/live.blood` | kubectl runner, kubeconfig parsing, live inventory/metrics parsing, detail/logs/events/YAML parsing, Terminal commands, actions, settings persistence, bundled font resolution |
| `src/update.blood` | GitHub Releases check, semantic version comparison, release asset picker, background update worker service, macOS bundle installer |
| `src/version.blood` | Current Plexus release version, stamped from the git tag by the release workflow |
| `src/main.blood` | App state, onboarding, workspace views, resource detail pages and tabs, overlays, top-bar update button, I/O wiring, entry point |
| `src/main_tests.blood` | Data, state, onboarding, history, detail navigation/tabs/pod menus, update state/button, and headless UI interaction tests |
| `src/live_tests.blood` | Quantity/age parsing, Kubernetes JSON status inference, metrics aggregation, detail/service/event parsing, terminal command quoting, settings JSON, font resolution, command construction |
| `src/update_tests.blood` | Version comparison, release asset selection, GitHub response parsing, and install guardrail tests |
| `assets/AppIcon.icns` / `assets/AppIcon.png` | macOS Dock/application icon and its 1024px master artwork |
| `assets/fonts/` | Bundled OpenMono Regular typeface and SIL Open Font License 1.1 |
| `assets/icons/` | Lucide ISC license notice |
| `src/icons.blood` | Generated Lucide vector path data and native canvas painter |
| `docs/` | Rendered previews of onboarding, browse, detail pages, logs, YAML, events, Pod context menu, context picker, and utilization |
| `.github/workflows/release.yml` | Tag-triggered macOS app build and GitHub Release publishing |
| `scripts/demo/orbstack-demo.yaml` | Demo namespaces, workloads, service, ingress, config, cronjob, job, and database for a real local OrbStack cluster |
| `scripts/seed-orbstack-demo.sh` | Starts OrbStack Kubernetes, applies the demo manifest, and installs metrics-server for live utilization values |

## Current limits and next steps

- **Snapshot polling, not resource watches** — cluster inventory polls every 5 seconds rather than using Kubernetes watch streams; the Logs tab is the exception and uses a persistent follow stream.
- **Refresh and post-action reloads still block** — startup, onboarding connect, context switching, and detail tabs use background jobs with a loader/spinner, but `⌘R` and the snapshot refresh after a live action still run synchronously; an unreachable cluster can pause the window until kubectl times out. Background kubectl jobs use `--request-timeout=20s`.
- **Log tail is capped in memory** — the Logs tab keeps the latest 5,000 lines in memory (trimming older lines when nothing is selected) and reconnects with a fresh 500-line tail plus overlap deduplication; it does not yet resume server-side with `--since-time`.
- **Line-level selection** — log and YAML copying selects whole rows (click or Shift-click); partial character selection inside a row is not available yet.
- **Terminal-backed shell and edit** — Open Shell and Edit YAML require macOS Terminal and `kubectl`; they are launched in Terminal rather than embedded in the app.
- **All Resources is built-ins plus Secret metadata** — the list covers the common built-in workloads, networking, config, storage, policy, quota, and RBAC objects, plus Secrets from namespace/name/type/creation-time metadata only (secret values are never shown or stored in job files). Arbitrary CRDs are not listed yet, and scaling and port-forwarding are not wired yet.
- **Live cards have no history** — the Utilization view shows current snapshots; time-series charts remain a demo-mode feature until a metrics history is collected.
- **Namespace names only** — kubeconfigs with multiple files merged via `$KUBECONFIG` are handled through `kubectl`, but Plexus remembers one explicit file path rather than the whole search list.
- **Self-update requires the packaged app** — the updater swaps the running `Plexus.app` bundle from `Plexus.app.zip`; a raw `build/plexus` binary still checks for updates and shows the button, but installing reports that updates can only be installed from the packaged app. Update checks run at launch and every six hours (there is no separate manual-check screen yet).

Natural next steps: Kubernetes resource watches, log resume with `--since-time`, scaling and port-forward controls, a manual update-check control, and smoother background refresh progress indicators.

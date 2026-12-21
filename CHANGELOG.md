# Changelog

## [3.2.0](https://github.com/tmux-revamped/tmux-kube-revamped/compare/v3.1.1...v3.2.0) (2026-12-21)

### Bug Fixes

* **ci:** keep node_modules out of coverage gate ([7c90ef1](https://github.com/tmux-revamped/tmux-kube-revamped/commit/7c90ef115c8e4709c41a2e879c195d8cfa1f059e))
* offer no file after a fish option's value ([7d94d6a](https://github.com/tmux-revamped/tmux-kube-revamped/commit/7d94d6afca04717ad600273ceafe98c71ad752ac))

### Features

* draw shorter kube forms on narrow clients ([dc0d1e6](https://github.com/tmux-revamped/tmux-kube-revamped/commit/dc0d1e6f73ce4cabb739f1fb37258a7c70d52b10))
* drop the namespace on narrow clients ([2803bb0](https://github.com/tmux-revamped/tmux-kube-revamped/commit/2803bb0e4de84993d566aad7318b6f55b16d5808))

## [3.1.1](https://github.com/tmux-revamped/tmux-kube-revamped/compare/v3.1.0...v3.1.1) (2026-11-30)

### Bug Fixes

* meet the family's lint and test rules ([01d74d3](https://github.com/tmux-revamped/tmux-kube-revamped/commit/01d74d323cdc3d0bc1d6942a5809ea608019a303))

## [3.1.0](https://github.com/tmux-revamped/tmux-kube-revamped/compare/v3.0.0...v3.1.0) (2026-11-19)

### Bug Fixes

* double the percent sign in a status job ([e956f9a](https://github.com/tmux-revamped/tmux-kube-revamped/commit/e956f9a29fbc5b1755e2b89acedaa51a7c21d1c8))
* fold a table wider than the terminal ([6d304ea](https://github.com/tmux-revamped/tmux-kube-revamped/commit/6d304ea47ad21be021aa5622827d0517f664b17b))
* leave no error after Ctrl-C in a popup ([0d02fd2](https://github.com/tmux-revamped/tmux-kube-revamped/commit/0d02fd2b037528da908043305ebeea88fe721ae0))
* read the grep of macOS as bsd in doctor ([d43337a](https://github.com/tmux-revamped/tmux-kube-revamped/commit/d43337adaac79fd653449f10f7658ae4cbc5919e))
* stop a recording that hangs ([4bdeba3](https://github.com/tmux-revamped/tmux-kube-revamped/commit/4bdeba3df34325b695898f693eee1d84b7532f8b))

### Features

* name unknown setting values in doctor ([300b0aa](https://github.com/tmux-revamped/tmux-kube-revamped/commit/300b0aa4c1902489296efdb7d67a32fe32f434e0))

## [3.0.0](https://github.com/tmux-revamped/tmux-kube-revamped/compare/v2.0.2...v3.0.0) (2026-11-18)

* feat!: rewrite the plugin in POSIX sh ([6656f70](https://github.com/tmux-revamped/tmux-kube-revamped/commit/6656f701ae2372f91df0daa874572ccbb5ed03b5)), closes [y-#S](https://github.com/y-/issues/S) [Desk#S](https://github.com/Desk/issues/S)

### Bug Fixes

* say why a key has nothing to show ([39a56af](https://github.com/tmux-revamped/tmux-kube-revamped/commit/39a56af8a84a33baaddf95ae3120aa3c9e049fa2))

### BREAKING CHANGES

* the script moved from src/kube.sh to bin/kube-revamped,
so a status line or a binding that calls src/kube.sh by hand must call
bin/kube-revamped status NAME or the matching command. The options that
held the time of each cached value, @kube_revamped_dangling_ts,
_cluster_ts,_user_ts,_reach_ts,_nodes_ts and_pods_ts, are no longer
written; @kube_revamped_value_ts holds the time of the reading. bash is
no longer required. A tmux option set to nothing now means its default,
where it used to stay empty.

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Fixed

* The popup key did nothing where `k9s` is not installed: the popup opened and
  closed at once. It now names the missing command in a message.
* The context menu, the namespace menu and the popup ended in silence with
  nothing to show. Each now says why: no context in the kubeconfig, no
  namespace from kubectl, or no current context yet.

## [2.0.2] - 2026-11-17

### Fixed

* The k9s popup wrote a `#` of the context or the namespace into the popup
  command as it was, which a tmux that expands formats there reads as a
  format. The command now writes each `#` through `printf '%b'`, so it reads
  the same on every tmux version.

## [2.0.1] - 2026-10-27

### Fixed

* A plugin directory whose path holds a space or an `&` broke every status-line
  placeholder: `/bin/sh` split the path at the space and backgrounded the
  command at the `&`, and bash 5.2 replaced the `&` with the placeholder. The
  path is now shell-quoted.

## [2.0.0] - 2026-10-17

### Changed

* **Breaking:** the context switcher is now bound to `prefix + M-k` by default,
  the key the family allocates to this plugin. It was unbound before. Set
  `@kube_revamped_menu_context_key` to `off` to leave it unbound, or to another
  key. The namespace switcher and the k9s popup stay unbound until set.

### Fixed

* With several KUBECONFIG files, the first file that sets current-context now
  wins, as kubectl resolves it. The 1.1.0 rule of the last one winning could show
  a context kubectl was not using.
* Context entries are parsed whole, so a name written before its context
  block, a quoted name with spaces, and a nested extensions list all
  resolve correctly.
* Context and namespace names are quoted in the switcher menus, the k9s
  popup and the key bindings, so a space, a quote, a semicolon or a # in a
  name, or in the plugin path, no longer breaks the command or runs as
  shell syntax.
* Each cluster probe now has a hard 5-second limit, so a kubectl stuck in
  an auth plugin or a dead VPN can no longer outlive the worker lock and
  let a second worker start beside it.

## [1.1.0] - 2026-06-29

### Added

* Context switcher and namespace switcher in the bar, opened with configurable
  keys via display-menu. The context list is read from the kubeconfig; the
  namespace list comes from the cluster only when you open that menu.
* k9s popup pinned to the current context and namespace, gated on tmux 3.2+.
* Full KUBECONFIG support: every file in the colon-separated list is read and
  merged, with the last current-context winning, so the shown context can no
  longer be wrong when KUBECONFIG names more than one file.
* Dangling-context warning: a current-context absent from the merged kubeconfig
  is flagged with a warning color and marker instead of a misleading name.
* Optional cluster + user in the segment, with a prod-context warning color.
* Opt-in async health badges fed by a detached worker: a reachability dot, a
  node-ready badge, and a non-running pod count. Every cluster call runs behind
  a seam and only when its probe is enabled, so the default plugin never forks
  kubectl and the render never blocks.
* A `doctor` report listing detected tools, kubeconfig readability, and whether
  the current context is dangling.

## [1.0.1] - 2026-06-23

### Changed

* Reviewed the upstream `jonmosco/kube-tmux` issues. Output stays clean in every
  state: an empty or absent current context renders nothing rather than garbled
  text (#22). The default segment color is a named color, so it survives the
  tmux 3.7 format-expansion change unharmed. No code change needed.

## [1.0.0] - 2026-06-22

### Added

* Current Kubernetes context and namespace in the status bar via #{kube},
  #{kube_context}, and #{kube_namespace}.
* Parses ~/.kube/config (honoring $KUBECONFIG) directly, so it needs no kubectl
  and never forks a process on render.
* Async cache in tmux server options with a detached background worker; the
  render never blocks and no temp file is written.
* Configurable icon, color, namespace visibility, refresh interval, and a
  hide-default toggle.

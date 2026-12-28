# Panel Stats

English · [简体中文](README.zh-CN.md) · [Releases](https://github.com/lu5je0/panel-stats/releases)

A system monitor for the **GNOME top bar** and **macOS menu bar**, built with Rust and GPUI.

<p align="center">
  <img src="docs/images/top-bar.png" width="98%" alt="CPU and memory rings on the left of the GNOME top bar">
</p>

<p align="center">
  <img src="docs/images/overview.png" width="32%" alt="Six live metrics and a ranked process list">
  <img src="docs/images/cpu-detail.png" width="32%" alt="Per-core load, CPU usage and package temperature">
  <img src="docs/images/network-detail.png" width="32%" alt="Download and upload rates alongside Wi-Fi connection details">
</p>

Click a card to explore up to an hour of history, check temperatures, or find which processes are using bandwidth. History stays in memory.

*The panel screenshots show GNOME with the Chinese interface. All images use sample data.*

## Install

On GNOME Shell 51 (x86_64) or Apple silicon, Nix builds from source by default.
For the prebuilt release, use `github:lu5je0/panel-stats#prebuilt`.

```sh
nix profile add github:lu5je0/panel-stats
```

- **GNOME** — Sign out and back in, then run `gnome-extensions enable panel-stats@lu5je0`.
- **macOS** — Run `panel-stats`. The app is ad hoc signed and has no Apple notarization.

## Develop

Run `nix build` for the complete application. To keep both caches across Nix
garbage collection, run `nix build .#panel-stats-crates -o result-crates` and
`nix build .#panel-stats-deps -o result-deps` and keep the links.

```sh
nix develop -c cargo build --locked
nix develop -c cargo test --locked
```

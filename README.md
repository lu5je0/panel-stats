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

The outer ring shows CPU usage and the inner ring shows memory usage. Click a card to explore up to an hour of history, check temperatures, or find which processes are using bandwidth. History stays in memory.

*Screenshots show the Chinese interface on GNOME with sample data.*

## Install

On GNOME Shell 51 (x86_64) or Apple silicon, run the following with Nix.

```sh
nix profile add github:lu5je0/panel-stats
```

- **GNOME** — Sign out and back in, then run `gnome-extensions enable panel-stats@lu5je0`.
- **macOS** — Run `panel-stats`. The app is ad hoc signed and has no Apple notarization.

## Develop

```sh
nix develop -c cargo build --locked
nix develop -c cargo test --locked
```

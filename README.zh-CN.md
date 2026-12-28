# Panel Stats

[English](README.md) · 简体中文 · [下载](https://github.com/lu5je0/panel-stats/releases) · [详细说明](docs/guide.zh-CN.md)

运行在 **GNOME 顶栏**和 **macOS 菜单栏**的系统监控工具，使用 Rust 和 GPUI 开发。

<p align="center">
  <img src="docs/images/top-bar.png" width="98%" alt="GNOME 顶栏左侧的 CPU 和内存双环">
</p>

<p align="center">
  <img src="docs/images/overview.png" width="32%" alt="六张监控卡片与进程排行">
  <img src="docs/images/cpu-detail.png" width="32%" alt="分核负载、CPU 使用率与封装温度">
  <img src="docs/images/network-detail.png" width="32%" alt="上下行速率曲线与 Wi-Fi 连接信息">
</p>

点开卡片，可以回看最近一小时的曲线、查看温度，或找出占用带宽的进程。历史数据只保存在内存里。

*面板截图来自 GNOME。所有图片均使用示例数据。*

## 安装

支持 GNOME Shell 51（x86_64）和 Apple 芯片的 Mac。Nix 默认从源码构建。需要预编译包时，使用 `github:lu5je0/panel-stats#prebuilt`。

```sh
nix profile add github:lu5je0/panel-stats
```

- **GNOME** — 注销并重新登录，运行 `gnome-extensions enable panel-stats@lu5je0`。
- **macOS** — 运行 `panel-stats`。应用已做本地签名，未经 Apple 公证。

## 本地开发

```sh
nix develop -c cargo build --locked
nix develop -c cargo test --locked
```

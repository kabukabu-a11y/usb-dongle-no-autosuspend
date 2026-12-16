# usb-dongle-no-autosuspend

KernelSU module to disable USB autosuspend for 2.4G remote dongles (fixes first keypress being dropped after idle).

## 概要

2.4GリモコンのUSBドングルに対するUSB autosuspend（自動サスペンド）を無効化するKernelSUモジュールです。

ドングルがアイドル状態でサスペンドすると、復帰直後の最初のキー入力が落ちてしまうことがあります。本モジュールは対象ドングルを常時起きた状態に保ち、この問題を回避します。

## 対象

- VID `1915` / PID `1025` のG20S等の2.4Gドングル
- Pixel 8で動作確認

## 仕組み

対象デバイスについて、以下を設定します。

- `power/control` を `on` に設定
- `autosuspend_delay_ms` を `-1` に設定
- ドングル本体だけでなく、親ハブにも同様に適用
- 5秒間隔で設定を再適用（再接続や再列挙の後も有効に保つため）

## インストール方法

1. [Releases](https://github.com/kabukabu-a11y/usb-dongle-no-autosuspend/releases) から `usb-dongle-no-autosuspend-v1.0.zip` をダウンロードします。
2. KernelSU-Nextで、モジュールとしてそのzipをインストールします。
3. 端末を再起動します。

## ライセンス

Apache License 2.0（[LICENSE](LICENSE)）

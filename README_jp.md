[English](README.md) | 日本語

![FakeClockUp](Artwork/Images/cover.jpg)

# FakeClockUp

脱獄した iOS デバイスで、システムやアプリのアニメーションを速く (または遅く) するツイークです。

Yusuke Ito さん (@novi_) の [FakeClockUp](https://github.com/novi/FakeClockUp) を、rootless / roothide 向けに作り直したものです。

## 対応環境

- iOS 15 - 26
- rootless / roothide

動作確認: iPhone 7 Plus (15.1) / iPhone 14 Pro (16.5) / iPad Pro 11" (17.0) / iPad 7 (18.3.2) / iPhone 11 Pro (26.0.1)

## インストール

リポジトリ https://cydia.ichitaso.com を追加して「FakeClockUp」をインストールしてください。

## スクリーンショット

| 設定 | Animation Speed | Enabled Applications | Disabled Applications |
|---|---|---|---|
| <img src="Artwork/Images/FakeClockUp-01.png" width="200"> | <img src="Artwork/Images/FakeClockUp-02.png" width="200"> | <img src="Artwork/Images/FakeClockUp-03.png" width="200"> | <img src="Artwork/Images/FakeClockUp-04.png" width="200"> |

## 設定項目

| 項目 | 内容 |
|---|---|
| Enabled | FakeClockUp 全体のオン / オフを切り替えます。 |
| Animation Speed | アニメーションの速さの倍率です。小さいほど速くなります (0.4 = 2.5倍速)。バネのアニメーションも同じ倍率で速くなり、跳ね返りの感じはそのまま残ります。アイコンの揺れや文字カーソルの点滅のように繰り返すアニメーションは、通常の速さのままです。 |
| Disable in SpringBoard | SpringBoard (ホーム画面、App スイッチャーなど) とウィジェットで無効にします。Whitelist Mode のオン / オフに関係なく効きます。 |
| Whitelist Mode | オン (初期値): 選んだアプリだけで有効になります。オフ: 選んだアプリ以外のすべてで有効になります。すべてのアプリを速くしたいときはオフにしてください。SpringBoard はこの設定の影響を受けないので、Disable in SpringBoard を使ってください。 |
| Enabled / Disabled Applications | 有効にするアプリ (Whitelist Mode オン) または無効にするアプリ (Whitelist Mode オフ) を選びます。アプリの拡張機能も同じ設定になります。 |
| Reset Settings | 設定ファイルを削除して初期値に戻します。 |

設定はリスプリングなしですぐ反映されます。

初期設定 (Whitelist Mode オン、アプリ未選択) では、SpringBoard だけが速くなります。フォルダの開閉、アプリの起動と終了、App スイッチャーなどが対象です。アプリ内の画面遷移も速くしたい場合は、そのアプリをリストに追加してください。

オリジナルの FakeClockUp (`jp.novi.fakeclockup`) の設定は引き継がれません。

## 歴史

- 2011年1月: novi さんが作った FakeClockUp を、moyashi さん ([ひとりぶろぐ](http://hitoriblog.com/?p=1967)) が代理で公開
- 2012年10月: r_plus さんの改良版を ichitaso リポジトリで配布 ([Will feel Tips](https://ichitaso.com/ipad/iphone-jbapp-fakeclockup/))
- 2026年: rootless / roothide 向けに作り直し、1.0.0 として公開

## クレジット

- オリジナル作者: Yusuke Ito ([@novi_](https://x.com/novi_))
- アプリごとの設定: moyashi (@hitoriblog)
- Special thanks: @r_plus
- rootless / roothide 対応: ichitaso

## ライセンス

[Apache License, Version 2.0](LICENSE) で公開しています。ただし、アプリ一覧 (`Preferences/FCAppListController.h` と `.m`) は除きます。

アプリ一覧は All rights reserved です ([LICENSE-AppList](LICENSE-AppList))。書面での許可なく、他のプロジェクトでの再利用や、AI の学習・AI コーディングツールでの利用はできません。

このプロジェクトはオリジナルの FakeClockUp を改変したものです。オリジナルからの変更は ichitaso によるものです。

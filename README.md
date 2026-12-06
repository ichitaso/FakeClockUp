English | [日本語](README_jp.md)

![FakeClockUp](Artwork/Images/cover.jpg)

# FakeClockUp

Speeds up (or slows down) system and app animations on jailbroken iOS devices.

This is a maintained fork of [FakeClockUp](https://github.com/novi/FakeClockUp) by Yusuke Ito (@novi_), updated for rootless and roothide jailbreaks.

## Compatibility

- iOS 15 - 26
- rootless / roothide

Tested: iPhone 7 Plus (15.1) / iPhone 14 Pro (16.5) / iPad Pro 11" (17.0) / iPad 7 (18.3.2) / iPhone 11 Pro (26.0.1)

## Installation

Add the repo https://cydia.ichitaso.com and install "FakeClockUp".

## Screenshots

| Settings | Animation Speed | Enabled Applications | Disabled Applications |
|---|---|---|---|
| <img src="Artwork/Images/FakeClockUp-01.png" width="200"> | <img src="Artwork/Images/FakeClockUp-02.png" width="200"> | <img src="Artwork/Images/FakeClockUp-03.png" width="200"> | <img src="Artwork/Images/FakeClockUp-04.png" width="200"> |

## Settings

| Setting | Description |
|---|---|
| Enabled | Turns FakeClockUp on or off everywhere. |
| Animation Speed | Duration multiplier for standard Core Animation animations. Lower is faster (0.4 = x2.5). Spring animations are sped up by the same amount and keep their original bounce. Looping animations such as the icon jiggle and the text cursor blink stay at normal speed. |
| Disable in SpringBoard | Disables FakeClockUp in SpringBoard (home screen, app switcher, etc.) and widgets. Works the same with Whitelist Mode on or off. |
| Whitelist Mode | On (default): FakeClockUp works only in the selected apps. Off: FakeClockUp works in all apps except the selected ones. Turn it off to speed up every app. SpringBoard is not affected; use Disable in SpringBoard instead. |
| Enabled / Disabled Applications | Apps where FakeClockUp works (in Whitelist Mode) or is disabled (with Whitelist Mode off). Their app extensions follow the same setting. |
| Reset Settings | Deletes the settings file and restores all defaults. |

Changes take effect right away without a respring.

With the default settings (Whitelist Mode on, no apps selected), only SpringBoard is sped up: folders, app launch and close, the app switcher and so on. Add apps to the list if you want their in-app transitions faster too.

Settings from the original FakeClockUp (`jp.novi.fakeclockup`) are not carried over.

## History

- January 2011: FakeClockUp by novi is released, published on novi's behalf by moyashi ([hitoriblog](http://hitoriblog.com/?p=1967), Japanese)
- October 2012: r_plus's improved version is distributed on ichitaso's repo ([Will feel Tips](https://ichitaso.com/ipad/iphone-jbapp-fakeclockup/), Japanese)
- 2026: Reworked for rootless / roothide and released as 1.0.0

## Credits

- Original author: Yusuke Ito ([@novi_](https://x.com/novi_))
- Per-app settings: moyashi (hitoriblog)
- Special thanks: r_plus
- Rootless / roothide update: ichitaso

## License

Licensed under the [Apache License, Version 2.0](LICENSE), except for the app list (`Preferences/FCAppListController.h` and `.m`).

The app list is all rights reserved ([LICENSE-AppList](LICENSE-AppList)). Without written permission, it may not be reused in other projects or used with AI training or AI coding tools.

This project is a modified version of the original FakeClockUp. Changes from the original are made by ichitaso.

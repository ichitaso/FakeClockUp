# FakeClockUp

Speeds up (or slows down) system and app animations on jailbroken iOS devices.

This is a maintained fork of [FakeClockUp](https://github.com/novi/FakeClockUp) by Yusuke Ito (@novi_), updated for rootless and roothide jailbreaks.

## Compatibility

- iOS 15 - 26
- rootless / roothide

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

Settings from the original FakeClockUp (`jp.novi.fakeclockup`) are not carried over.

## Credits

- Original author: Yusuke Ito ([@novi_](https://x.com/novi_))
- Per-app settings: moyashi (hitoriblog)
- Special thanks: r_plus
- Rootless / roothide update: ichitaso

## License

Licensed under the [Apache License, Version 2.0](LICENSE).

This project is a modified version of the original FakeClockUp. Changes from the original are made by ichitaso.

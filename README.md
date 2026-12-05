# Dotfiles

A collection of my dotfiles for quickly setting up a new development machine.

On a new machine, run [`link-dotfiles.sh`](link-dotfiles.sh) (e.g. `bash /path/to/dotfiles/link-dotfiles.sh`) to symlink these configs into `$HOME` and `$HOME/.config`.

## Stream Deck

[`stream-deck/`](stream-deck) holds my Stream Deck profiles and my own plugin, Tony Dang's Controls ([`stream-deck/plugins/td-controls/`](stream-deck/plugins/td-controls)). The plugin has three actions: Toggle App, Hide All Apps and Toggle Headphones.

Set up on a new Mac:

1. Install the [Stream Deck app](https://www.elgato.com/downloads), open it once, then quit it.
2. Install `blueutil`, which the Toggle Headphones action needs: `brew install blueutil`.
3. Run `link-dotfiles.sh`. It links the profiles and the plugin into `~/Library/Application Support/com.elgato.StreamDeck/`. It skips them if the Stream Deck app is running.
4. Open the Stream Deck app.
5. From the Elgato Marketplace, install the Camera Hub and Clocks plugins. Some buttons use them.
6. Press the headphones button once and allow Bluetooth access for Bluetooth Helper.

The profiles belong to my devices by serial number, so they only show up on those devices. If you use them with your own devices:

1. Quit the Stream Deck app.
2. In each profile's `stream-deck/profiles/*.sdProfile/manifest.json`, change the serial number in `Device.UUID` (the last part, as in `@(1)[4057/132/SERIAL]`) to your device's serial number. The middle number is the device model, so only use a profile with the same kind of device.
3. Open the app again.

The Toggle Headphones action finds the headphones by their Bluetooth name. To use other headphones, change the "Headphones" field in the button's settings in the Stream Deck app. The headphones must already be paired with the Mac.

After changing the plugin code, rebuild it and restart the app:

```bash
cd stream-deck/plugins/td-controls
pnpm install
pnpm build
```

## Vendored: rose-pine/btop

Source: https://github.com/rose-pine/btop (`main`)

Update:

```bash
git subtree pull --prefix=btop/themes https://github.com/rose-pine/btop.git main --squash
```

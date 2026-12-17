# My ZMK config for the MoErgo Glove80

![Photo](img/glove80_photo.png)

Based on [MoErgo's template](https://github.com/moergo-sc/glove80-zmk-config) and [Gaétan Lepage's flake](https://github.com/GaetanLepage/glove80-zmk-config).

This repo contains the current config for my Glove80 keyboard.
The keymap was initially built using MoErgo's [Layout Editor](https://my.glove80.com),
however it is now maintained using [Keymap Editor] with occasional manual tweaking.

The keyboard firmware can be built locally using `nix`, which is also used for [automatic builds].

[Keymap Drawer] is used to render images of each layer (see below).

## Layers

### Base Layers

The default base layer uses Colemak. The computer must use the US keyboard layout.

Some keys have a second function when you hold them:

| Hold | Function |
|---|---|
| `Delete` (left thumb) or `/` | Emacs layer |
| `Enter` (right thumb) or `;` | Symbols layer |
| `Esc` | Numbers and navigation layer |
| `Tab` | Super |
| Inner key of the right thumb (next to `Ctrl`) | Qwerty |

To repeat one of these keys, tap it, and then hold it.

![Default](img/glove80_default.svg)

There is a secondary Qwerty base layer. Hold the inner key of the right thumb to use it for a short time. To keep it on, hold `Magic` and press the same key. Do it again to go back to Colemak.

The `;` and `/` holds work in this layer also, and the Emacs commands move to the Qwerty letters.

![Qwerty](img/glove80_qwerty.svg)

### Emacs

This layer sends Emacs commands. It uses the same letters as the `emacs-layer` repository, which the ErgoDox EZ and the USB to USB converter share.
The thumb key leaves all the fingers free. The `/` key does the same as on the other keyboards.

These commands are only on the Glove80:

| Key | Sends | Action |
|---|---|---|
| `Esc` | `C-g` | Quit |
| `Z` | `C-/` | Undo |
| `M` | `M-b` | Back one word (below `N`, forward one word) |
| `Backspace` | `M-DEL` | Cut the previous word |
| `P` | `C-x p f` | Open a file in the project |
| `R` | `M-s r` | Search in files (ripgrep) |
| `;` | `C-.` | Embark |
| `=` | `C-=` | Expand the region |

Commands with one step repeat while you hold the key, for example `N` and `M`.
The `H` key types `~/` without a space, because the US layout has no dead keys.

![Emacs](img/glove80_emacs.svg)

When the Qwerty layer is on:

![Emacs on Qwerty](img/glove80_emacs_qwerty.svg)

### Gaming

A gaming layer extends Qwerty, shifting WASD to a more comfortable position.

![Gaming](img/glove80_gaming.svg)

### Symbols

The symbols layer has the same positions as the ErgoDox EZ: brackets on the left hand, and a number pad on the right hand.

![Symbols](img/glove80_symbols.svg)

### Numbers & Navigation

Hold `Esc` for the arrows and a number pad. While you hold it, press the thumb key `Delete` to lock the layer. Press it again to unlock the layer.

![Numbers & Navigation](img/glove80_navigation.svg)

I may consider switching from a numpad layout to a 2x 4-finger numrow in an attempt to keep everything closer to the home row. Alternatively, moving the `0` key up may have the same effect.

### MoErgo's Magic Layer

As standard on all Glove80 keyboards, a Magic layer provider access to system utilities, such as Bluetooth settings and RGB lighting config.

![Magic Layer](img/glove80_magic.svg)
 
### Layer lights

Each layer lights its own keys in its own colors. The Colemak layer stays dark to save power.
The lights are on from the start. If you chose another light mode, hold `Magic` and press `L` to go back to this one.
Hold `Magic` and press `P` for more brightness, or `T` for less.

When you tap `Magic`, the left half shows its status for 10 seconds. This display covers the layer colors:

| Keys | Meaning |
|---|---|
| `Tab` to `G` | Battery of the left half. More lit keys mean more charge. |
| `Esc` to `D` | Battery of the right half. All red means no connection. |
| `=` to `5` | Active layers |
| `Space`, `Ctrl`, `Shift`, `Delete` | Bluetooth computers |
| Left `Alt` | USB |

Green means 40% or more, yellow means 20% to 39%, and red means less than 20%.

The colors are in `underglow-layer` in `config/glove80.keymap`. When you move a key, move its color too.

The official firmware does not have this function. `flake.nix` uses [pull request 36](https://github.com/moergo-sc/zmk/pull/36) of the MoErgo firmware, fixed to one commit.

## Setup

### Install the tools

To install the tools for `./glove80` and for the layer images, run these commands in this repository. You need [mise](https://mise.jdx.dev).

```sh
mise trust
mise install
mise exec -- uv sync
```

The last command installs Keymap Drawer into `.venv`, from `pyproject.toml` and `uv.lock`.

mise does not install `udisks2`, because it is a system service. Install it with the package manager of your system.

To draw the layer images again after a change to the keymap, run `mise run draw`. GitHub also does this after each push.

### Program the keyboard

On Linux, run this command and do the steps that it shows:

```sh
./glove80 flash
```

The command downloads the newest build of `main` from GitHub. It then waits for each half, the right half first, and copies the firmware to it.
You need `udisks2`, and `gh` must be logged in to GitHub (`gh auth login`).

| Command | Use |
|---|---|
| `./glove80 flash FILE.uf2` | Use a firmware file on the computer |
| `./glove80 flash left` | Program one half only |
| `./glove80 keys` | Show the key combinations for programming mode |
| `./glove80 show emacs` | Draw a layer in the terminal |

### Flashing Firmware with Nix

Before flashing, ensure `udisks2` is setup and enabled so that the keyboard can mount its bootloader storage device.

- [`services.udisks2.enable`](https://nixos.org/manual/nixos/stable/options#opt-services.udisks2.enable) NixOS option
- `systemctl status udisks2.service`
- `udisksctl status`

#### Flashing automatically

The easiest way to flash the firmware is using `nix run`.

- `cd` into the project root
- Connect the **right** half (in bootloader mode)
- Run `nix run`
- Connect the **left** half (in bootloader mode)
- Run `nix run`
- Done!

#### Flashing manually

You can also manually copy the `uf2` firmware file to the keyboard.

The firmware can be built locally using `nix build` and will be written to `./result/glove80.uf2`.
Alternatively, the firmware can be downloaded from [GitHub Actions][automatic builds]'s artifacts.

Connect the keyboard half in bootloader mode, then copy the firmware file into the keyboard's USB storage.
The keyboard will unmount when it has finished flashing.

### Booting into bootloader mode

See the [user guide](https://docs.moergo.com/glove80-user-guide/customizing-key-layout/#putting-glove80-into-bootloader-for-firmware-loading) for more info.

- Hold the `C6 R6` key (extreme bottom corner)
- Also hold the `C3 R3` key (middle-finger; Colemak `F` or `U`, Qwerty `E` or `I`)
- Power on the keyboard

![Activating bootloader](https://docs.moergo.com/glove80-user-guide/images/bootloader-power-up-method.png)

#### You can tell if a Glove80 half is in bootloader mode using the red LED next to the power switch:

- Slow LED: in bootloader mode and connected via USB.
- Fast LED: in bootloader mode but there is no USB connection.
- Solid or no LED: not in bootloader mode.

### Factory reset

See the [user guide](https://docs.moergo.com/glove80-user-guide/troubleshooting/#configuration-factory-reset-and-re-pairing-left-and-right-halves) for more info.

Similar to booting into bootloader mode, but use `R2` (numrow) instead of `R3`. Hold for ~5s powered on, before powering off again.

![Activating reset](https://docs.moergo.com/glove80-user-guide/images/configuration-factory-reset.png)

Note, the reset will not affect the saved keymap. Instead it wipes things like Bluetooth devices.

To re-pair the two halves: first power both on at the same time, then toggle RGB on/off with (Colemak) `Magic`+`B` or (Qwerty) `Magic`+`T`.

### Bluetooth

See the [user guide](https://docs.moergo.com/glove80-user-guide/operating-glove80-wirelessly) for more info.

#### Status

When tapping the `Magic` key, status indicators will appear on the Bluetooth keys.

<!-- Catppuccin themed "LED indicator" bullet points 😅 -->
<p>
  <img alt="White LED"
    title="White LED"
    height="11"
    hspace="4"
    src="https://github.com/MattSturgeon/glove80-config/assets/5046562/46cf34a5-efa4-4b6c-a9d5-703b4d4c32bd">
  <strong>Connected</strong> (in use)
  <br>
  <img alt="Green LED"
    title="Green LED"
    height="11"
    hspace="4"
    src="https://github.com/MattSturgeon/glove80-config/assets/5046562/41369794-bf61-4873-b7fc-4949868a322e">
  <strong>Connected</strong> (not in use)
  <br>
  <img alt="Red LED"
    title="Red LED"
    height="11"
    hspace="4"
    src="https://github.com/MattSturgeon/glove80-config/assets/5046562/da7e6899-9833-4c82-a856-947f8f429d1a">
  <strong>Paired</strong> (not connected)
  <br>
  <img alt="Purple LED"
    title="Purple LED"
    height="11"
    hspace="4"
    src="https://github.com/MattSturgeon/glove80-config/assets/5046562/0579c055-75ff-4ddd-9a99-a7fadd3df992">
  <strong>Not paired</strong>
</p>


#### Pairing

- First ensure the profile is unpaired (white status LED)
- Select the profile
- Pair using the host device's interface

#### Unpairing

Unpair the selected Bluetooth profile using the `BT_Clear` key (see [magic layer] above). Alternatively unpair all devices using `BT_Clear_All`.


## Resources
- [@nickcoutsos]'s [Keymap Editor] ([webapp](https://nickcoutsos.github.io/keymap-editor)).
- [@caksoylar]'s [Keymap Drawer].

- [Glove80 User Guide](https://docs.moergo.com/glove80-user-guide/).
- [Glove80 Troubleshooting](https://docs.moergo.com/troubleshooting-faqs/).
- MoErgo's [Glove80 Support](https://moergo.com/glove80-support) page.
- MoErgo's [Discord Server](https://moergo.com/discord).

- [ZMK Documentation](https://zmk.dev/docs).
- ZMK's [Discord Server](https://discord.gg/8cfMkQksSB).

- MoErgo's [ZMK Distribution](https://github.com/moergo-sc/zmk).

[magic layer]: #moergos-magic-layer
[automatic builds]: https://github.com/MattSturgeon/glove80-config/actions/workflows/build.yml
[@nickcoutsos]: https://github.com/nickcoutsos
[@caksoylar]: https://github.com/caksoylar
[Keymap Editor]: https://github.com/nickcoutsos/keymap-editor
[Keymap Drawer]: https://github.com/caksoylar/keymap-drawer

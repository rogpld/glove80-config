{
  flake,
  pkgs,
}:
let
  inherit (flake.inputs) glove80-zmk;
  firmware = import glove80-zmk { inherit pkgs; };

  # Start with the layer lights on (light mode 4). The firmware has no option for this.
  # The new settings name makes the keyboard ignore a light mode that it saved before.
  layerLightsOn =
    zmk:
    zmk.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace src/rgb_underglow.c \
          --replace-fail "layer_enabled : false" "layer_enabled : true" \
          --replace-fail "current_effect : CONFIG_ZMK_RGB_UNDERGLOW_EFF_START" "current_effect : UNDERGLOW_EFFECT_LAYER_INDICATORS" \
          --replace-fail 'settings_name_steq(name, "state", &next)' 'settings_name_steq(name, "layers", &next)' \
          --replace-fail '"rgb/underglow/state"' '"rgb/underglow/layers"'
      '';
    });

  keymap = ../config/glove80.keymap;
  kconfig = ../config/glove80.conf;

  left = layerLightsOn (
    firmware.zmk.override {
      inherit keymap kconfig;
      board = "glove80_lh";
    }
  );

  right = layerLightsOn (
    firmware.zmk.override {
      inherit keymap kconfig;
      board = "glove80_rh";
    }
  );
in
firmware.combine_uf2 left right

# Helpers shared by core/, coding/ and writing/.
{ pkgs }:
{
  # Explicit type: nixpkgs' wrapper defaults plugin config to viml.
  luaPlugin = plugin: config: {
    inherit plugin config;
    type = "lua";
  };

  # A profile's own runtime/ dir (lua/, luasnippets/, ...) as a bare plugin,
  # so require("core.x") etc. resolve via the runtimepath.
  mkRuntime = name: src: pkgs.runCommand name { } "cp -r ${src} $out";

  # lualine still calls the table form of vim.validate (deprecated since Nvim
  # 0.11) for components with on_click, like core/statusline.lua's
  # notification count. --replace-fail breaks the build once upstream changes
  # this code: then drop the override.
  lualine = pkgs.vimPlugins.lualine-nvim.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace lua/lualine/utils/fn_store.lua --replace-fail ${pkgs.lib.escapeShellArg "vim.validate {\n    id = { id, 'n' },\n    fn = { fn, 'f' },\n  }"} ${pkgs.lib.escapeShellArg "vim.validate('id', id, 'number')\n  vim.validate('fn', fn, 'function')"}
    '';
  });
}

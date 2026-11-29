# Home Manager config

My Home Manager setup for Linux (Omarchy) and macOS.

## Everyday commands

```sh
make build    # check that the config builds, without applying it
make switch   # apply the config
make update   # update nixpkgs and other inputs, then `make switch`
```

`make` picks the Linux or macOS config on its own.

## Hyprland config and app launchers

`dotfiles/hypr` and `dotfiles/app-launchers` work differently from the rest
of the repo: the files in `~/.config/hypr` and `~/.local/share/applications`
link straight to the files in this repo. In practice:

- **Edits apply right away.** Save the file in the repo. No switch needed.
- **New files need a switch.** `git add` the file, then `make switch`.

## After updating Omarchy

Omarchy updates sometimes edit these config files. Because they link to this
repo, the edits show up here.

1. Run `git diff` to see what Omarchy changed.
2. Commit the changes you want to keep.

### If you get a "Run hm-adopt" notification

Some Omarchy updates replace one of the links with a regular file. The change
then doesn't reach the repo, and `make switch` refuses to overwrite the file
("would be clobbered"). After each Omarchy update, a hook checks for this and
sends a notification if it finds any. To fix it:

1. Run `hm-adopt`. It copies those files back into the repo.
2. Run `git diff` to review what changed.
3. Run `make switch` to bring the links back.

Hyprland may show a config error banner while this happens. Run
`hyprctl reload` afterwards to clear it.

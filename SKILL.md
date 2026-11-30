---
name: shift-select
description: Install, debug, or change shift-select, a small macOS event tap that makes Shift+drag select text in Terminal.app by acting like fn+drag. Use when the user mentions shift-select, wants Shift+drag selection in Terminal.app while tmux, vim or another program has the mouse, reports that shift-select stopped working, or wants it to support another app or modifier key.
---

# shift-select

The repo is the folder this file is in (resolve the symlink if the skill was linked). The whole
program is `shift-select.swift`. Read it first: it is about 25 lines.

## How it works

- A `CGEvent` tap receives left-mouse down, dragged and up events for the login session.
- If Shift is held and the frontmost app is `com.apple.Terminal`, it removes the Shift flag and
  adds the fn flag. Terminal.app treats fn+drag as a native selection that bypasses mouse
  reporting. Every other event passes through unchanged.
- macOS can disable a tap on timeout or during secure input. The callback turns it back on.
- The launchd agent `local.shift-select` starts it at login. `KeepAlive` restarts it when it exits,
  so it starts working by itself soon after Accessibility is granted.

## Two facts that shape all work here

1. **Only the user can grant Accessibility.** Do not edit the TCC database or try to script the
   System Settings switch. Give the user the steps and the binary's absolute path, then wait.
2. **Rebuilding loses the grant.** The binary is ad-hoc signed, so a new build is a new program to
   macOS. The old entry can still look switched on while doing nothing: the user must remove it
   with - and add it again. Tell the user before rebuilding an installed copy.

## Install

1. Run `./install.sh` in the repo. It builds if needed, writes
   `~/Library/LaunchAgents/local.shift-select.plist` and loads it.
2. Ask the user to grant Accessibility: System Settings > Privacy & Security > Accessibility, +,
   Cmd+Shift+G, then the binary path that `install.sh` printed.
3. Run the checks below. Ask the user to try Shift+drag in Terminal; you cannot confirm that part.

Updating and uninstalling are in `README.md`.

## Debug

```sh
launchctl print gui/$(id -u)/local.shift-select | grep -E 'state|pid|last exit|program'
cat /tmp/shift-select.log
pgrep -fl shift-select
```

| What you see | Likely cause | What to do |
|---|---|---|
| Log says `no event tap`, last exit code 1 | Accessibility missing, or stale after a rebuild | User removes the entry and adds it again |
| Service not found | Not loaded | Run `./install.sh` |
| `program` path does not exist | The folder was moved | Run `./install.sh`, grant the new path |
| Running, but Shift+drag does nothing | Not Terminal.app, or a stale grant | Check the frontmost app's bundle id, then grant again |

The log keeps old messages, so compare it with the current service state. To compare with the
built-in behavior, have the user try fn+drag: if that does not select either, the problem is in
Terminal.app and not here.

## Change it

Make the smallest edit in `shift-select.swift` and keep it one readable file with no dependencies.

- **Another app:** get its id with `osascript -e 'id of app "iTerm"'` and extend the bundle id
  check. Other terminals may bypass mouse reporting with a different modifier (often Option), so
  ask the user which modifier works there by hand before choosing the flag to insert.
- **Another modifier key:** change `.maskShift` in both the test and the removal.
- **Other mouse buttons:** add event types to `mask`.

Check that it compiles without touching the installed binary:

```sh
swiftc -O shift-select.swift -o "$(mktemp -d)/shift-select"
```

Then tell the user that installing the change means granting Accessibility again, and run
`./install.sh` once they agree. Do not commit the built binary; `.gitignore` excludes it.

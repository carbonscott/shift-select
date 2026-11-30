# shift-select

Shift+drag to select text in macOS Terminal.app, even when the program inside it (tmux, vim,
htop, Claude Code and so on) has taken over the mouse.

Terminal.app already lets you do this with fn+drag. shift-select makes Shift+left-mouse act
like fn+left-mouse, in Terminal.app only. If it is not running, nothing changes.

## Install

You need macOS and Apple's command line tools (`xcode-select --install`).

```sh
git clone https://github.com/carbonscott/shift-select.git
cd shift-select
./install.sh
```

Then grant Accessibility, which macOS requires for changing mouse events:

1. Open System Settings > Privacy & Security > Accessibility.
2. Press **+**, then **Cmd+Shift+G**, and enter the binary's path, which `install.sh` prints.
3. Make sure its switch is on. It starts working within about 10 seconds.

Keep the cloned folder: the binary runs from there, at every login. If you move the folder,
run `./install.sh` again and grant Accessibility to the new path.

## Update

```sh
git pull
./install.sh
```

If this rebuilds the binary, macOS sees a new program: remove the old shift-select entry from the
Accessibility list with **-** and add it again.

## Uninstall

```sh
launchctl bootout gui/$(id -u)/local.shift-select
rm ~/Library/LaunchAgents/local.shift-select.plist
```

Then remove shift-select from the Accessibility list and delete the folder.

## If it does not work

```sh
launchctl print gui/$(id -u)/local.shift-select | grep -E 'state|last exit'
cat /tmp/shift-select.log
```

`no event tap; grant Accessibility to this binary` means the Accessibility step is missing or
stale. Remove the entry with **-** and add it again.

## What it can see

It receives left-mouse down, drag and up events and looks at their modifier flags. It does not
receive keystrokes, writes nothing but its own error message, and does not use the network. The whole
program is `shift-select.swift`, about 25 lines.

## Agent skill

`SKILL.md` teaches a coding agent how to install, debug and change shift-select. For Claude Code,
run this from the cloned folder:

```sh
mkdir -p ~/.claude/skills
ln -s "$PWD" ~/.claude/skills/shift-select
```

Then ask for what you want, for example "make shift-select work in iTerm2 too".

## What is in the folder

| File | What it is |
|---|---|
| `shift-select.swift` | The program |
| `install.sh` | Builds it and loads it with launchd |
| `local.shift-select.plist` | The launchd template; `install.sh` fills in the binary's path |
| `SKILL.md` | Directions for agents |

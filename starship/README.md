# Starship prompt

`starship.toml` is the [Starship](https://starship.rs) prompt config used by
**every user** on the machine. It is installed as `/etc/starship.toml`.

## How it works

Three things make the prompt the same for everyone:

| What | Where | Purpose |
|---|---|---|
| The `starship` program | `/usr/local/bin/starship` | On every user's `PATH` |
| `export STARSHIP_CONFIG=/etc/starship.toml` | `/etc/zsh/zshenv` | Points everyone at the shared config instead of `~/.config/starship.toml` |
| `eval "$(starship init zsh)"` | `/etc/zsh/zshrc` | Starts the prompt in every interactive zsh |

This applies to zsh only. Users whose shell is bash will not get the prompt.

## Setup

These steps are for Ubuntu/Debian. Run them from the root of this repo.

1. Install zsh if needed: `sudo apt install zsh`

2. Install starship. The official script puts it in `/usr/local/bin`:

   ```sh
   curl -sS https://starship.rs/install.sh | sh
   ```

3. Copy the config so all users can read it:

   ```sh
   sudo install -m 644 starship/starship.toml /etc/starship.toml
   ```

4. Add this line to the end of `/etc/zsh/zshenv`, once only
   (`sudo nano /etc/zsh/zshenv`):

   ```zsh
   export STARSHIP_CONFIG=/etc/starship.toml
   ```

5. Add this line to the end of `/etc/zsh/zshrc`, once only. Skip it if you already
   added it from the [zsh setup](../zsh/README.md):

   ```zsh
   eval "$(starship init zsh)"
   ```

6. Install a [Nerd Font](https://www.nerdfonts.com/font-downloads), which the icons need.
   This machine uses JetBrainsMono Nerd Font. Unzip the download into the system
   font folder so all users have it:

   ```sh
   sudo mkdir -p /usr/local/share/fonts/JetBrainsMonoNerd
   sudo unzip JetBrainsMono.zip -d /usr/local/share/fonts/JetBrainsMonoNerd
   sudo fc-cache -f
   ```

   If icons show as boxes, select the font in the terminal's profile settings.
   Over SSH, the font must be on the computer you are connecting **from**.

7. Open a new terminal.

## Check it

```sh
echo $STARSHIP_CONFIG    # /etc/starship.toml
starship explain         # describes each part of the current prompt
```

## Update it

`/etc/starship.toml` is a copy, not a link. After editing the file in this repo,
repeat step 3. The change shows at the next prompt.

## Use a personal prompt

A user who wants their own prompt can add this to `~/.zshrc`:

```zsh
export STARSHIP_CONFIG=~/.config/starship.toml
```

# Shared zsh config

`.zshrc.shared` holds the zsh settings used by **every user** on the machine:
history, completion, aliases, git/docker shortcuts, lazygit and nvm.
It is installed as `/etc/zsh/zshrc.shared`.

- [Structure](#structure)
- [Environment variables](#environment-variables)
- [Setup](#setup)
- [Check it](#check-it)
- [Update it](#update-it)
- [Autocompletion](#autocompletion)

## Structure

Files in `/etc/zsh/` apply to all users. Files in `~` apply to one user.
zsh reads them in this order:

| Order | All users | One user | Read by | Use it for |
|---|---|---|---|---|
| 1 | `/etc/zsh/zshenv` | `~/.zshenv` | Every zsh, including scripts | Environment variables |
| 2 | `/etc/zsh/zprofile` | `~/.zprofile` | Login shells (SSH, `zsh -l`) | Run once at login |
| 3 | `/etc/zsh/zshrc` | `~/.zshrc` | Interactive shells (a terminal) | Prompt, aliases, completion, keys |
| 4 | `/etc/zsh/zlogin` | `~/.zlogin` | Login shells | Run after everything else |

At each step the `/etc/zsh/` file is read first, then the one in `~`.

**Why this order?**

- **Environment first:** later files depend on it. `STARSHIP_CONFIG` is ready before
  `zshrc` starts starship.
- **Interactive settings later:** scripts don't need a prompt or aliases, so they skip `zshrc`.
- **System before user:** the last value set wins, so each user can override the shared settings.

`zshrc.shared` is not a standard zsh file. It loads only because the last lines of
`/etc/zsh/zshrc` say so:

```zsh
eval "$(starship init zsh)"                                    # start the prompt
[[ -r /etc/zsh/zshrc.shared ]] && source /etc/zsh/zshrc.shared # load the shared config
```

This setup uses only these files:

```text
/etc/zsh/zshenv              STARSHIP_CONFIG
/etc/zsh/zshrc               starts starship
└── /etc/zsh/zshrc.shared    shared config (this folder)
~/.zshrc                     personal settings, override the shared ones
```

## Environment variables

| Variable | Set in | Value |
|---|---|---|
| `PATH` (base) | `/etc/environment` | System folders; set at login for any shell |
| `STARSHIP_CONFIG` | `/etc/zsh/zshenv` | `/etc/starship.toml` |
| `PATH` (addition) | `/etc/zsh/zshrc.shared` | Adds `~/.local/bin` at the front |
| `NVM_DIR` | `/etc/zsh/zshrc.shared` | `/opt/nvm`; loading nvm also adds `node` to `PATH` |

Where to add a new one:

| Who needs it | File |
|---|---|
| All users, including scripts | `/etc/zsh/zshenv` |
| All users, only in a terminal | `.zshrc.shared` in this repo, then [update](#update-it) |
| Only you | `~/.zshenv`, or `~/.zshrc` if only needed in a terminal |

```zsh
export MY_VAR="value"            # new variable
export PATH="$HOME/bin:$PATH"    # add a folder to PATH, keeping the existing ones
```

Every user can read the files in `/etc/zsh/`, so never put passwords or tokens there.

## Setup

For Ubuntu/Debian. Run from the root of this repo.

1. Install zsh:

   ```sh
   sudo apt install zsh
   ```

2. Install [starship](../starship/README.md). Step 4 needs it.

3. Copy the shared config so all users can read it:

   ```sh
   sudo install -m 644 zsh/.zshrc.shared /etc/zsh/zshrc.shared
   ```

4. Open `/etc/zsh/zshrc` and add these lines at the **end**, once only:

   ```sh
   sudo nvim /etc/zsh/zshrc
   ```

   ```zsh
   eval "$(starship init zsh)"
   [[ -r /etc/zsh/zshrc.shared ]] && source /etc/zsh/zshrc.shared
   ```

5. Make zsh the login shell for each user, who then logs out and back in:

   ```sh
   sudo chsh -s /usr/bin/zsh <username>
   ```

6. As that user, create `~/.zshrc` if it is missing. This avoids zsh's first-run menu:

   ```sh
   touch ~/.zshrc
   ```

### Tools it uses

```sh
sudo apt install git btop bat
```

| Tool | Used by | If missing |
|---|---|---|
| `git` | `g`, `gs`, `gc`, ... | Aliases fail |
| `nvim` | `vi`, `vim` | Aliases fail |
| `btop` | `top` | Alias fails |
| `batcat` (package `bat`) | `bcat` | Alias fails |
| `lazygit` | `lg`, `Ctrl+G` | Skipped |
| `lazydocker` | `ld` | Skipped |
| `docker` | `d`, `dc`, `dps`, ... | Skipped |
| nvm in `/opt/nvm` | `node`, `npm` | Skipped |

## Check it

```sh
echo $SHELL                       # login shell: /usr/bin/zsh
tail -n 2 /etc/zsh/zshrc          # the two lines from step 4
zsh -n /etc/zsh/zshrc.shared      # syntax check; no output means OK
alias gs                          # gs='git status'
echo $HISTSIZE                    # 50000, unless ~/.zshrc overrides it
echo $STARSHIP_CONFIG             # /etc/starship.toml
print -l $path                    # PATH, one folder per line
type vi                           # what a command or alias really runs
```

Find where a setting comes from:

```sh
grep -n HISTSIZE /etc/zsh/* ~/.zshrc
```

Ubuntu's default `~/.zshrc` sets `HISTSIZE` and `SAVEHIST` to 1000.
Remove those lines to use the shared 50000.

## Update it

`/etc/zsh/zshrc.shared` is a copy, not a link. After editing the file in this repo:

```sh
diff zsh/.zshrc.shared /etc/zsh/zshrc.shared                      # see what differs
sudo install -m 644 zsh/.zshrc.shared /etc/zsh/zshrc.shared       # copy it
exec zsh                                                          # reload this terminal
```

## Autocompletion

`compinit` in `.zshrc.shared` turns completion on. It finds files named `_<command>`
in the folders listed in `$fpath`.

Check whether a command already has completion:

```zsh
echo ${_comps[docker]:-none}      # _docker = yes, none = no
print -l $fpath                   # folders that are searched
```

`git`, `docker`, `npm`, `curl`, `systemctl`, `fd` and `batcat` already work on this
machine. For others, use the method that fits the tool.

### 1. The tool can print a zsh completion file

Save it in `/usr/local/share/zsh/site-functions`, which is in `$fpath` for all users:

```sh
DIR=/usr/local/share/zsh/site-functions
starship completions zsh          | sudo tee $DIR/_starship    > /dev/null
sops completion zsh               | sudo tee $DIR/_sops        > /dev/null
tree-sitter complete --shell zsh  | sudo tee $DIR/_tree-sitter > /dev/null
kubectl completion zsh            | sudo tee $DIR/_kubectl     > /dev/null
gh completion -s zsh              | sudo tee $DIR/_gh          > /dev/null
```

Run only the lines for tools you have installed. For other tools, try `<tool> completion --help`.

### 2. The tool uses bash-style completion (aws, terraform, nomad)

Add this to `.zshrc.shared`, **below** `compinit`, then [update](#update-it):

```zsh
autoload -Uz bashcompinit && bashcompinit
(( $+commands[aws_completer] )) && complete -C "$commands[aws_completer]" aws
(( $+commands[terraform] ))     && complete -o nospace -C "$commands[terraform]" terraform
(( $+commands[nomad] ))         && complete -o nospace -C "$commands[nomad]" nomad
```

### 3. fzf keys (optional)

`Ctrl+R` searches history, `Ctrl+T` inserts a file path, `Alt+C` changes folder.
Install with `sudo apt install fzf`, then add this to `.zshrc.shared`, below `bindkey -e`
and `compinit`:

```zsh
[[ -r /usr/share/doc/fzf/examples/key-bindings.zsh ]] && source /usr/share/doc/fzf/examples/key-bindings.zsh
[[ -r /usr/share/doc/fzf/examples/completion.zsh ]]   && source /usr/share/doc/fzf/examples/completion.zsh
```

### Test it

Open a new terminal, type the command and a space, then press `Tab`.
If nothing changes, clear the completion cache and reload:

```sh
rm -f ~/.zcompdump*
exec zsh
```

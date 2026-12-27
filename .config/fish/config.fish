
### ADDING TO THE PATH
fish_add_path $HOME/.local/bin
fish_add_path $HOME/.cargo/bin

### EXPORT ###
set fish_greeting                                    # Supresses fish's intro message
set -x EDITOR "nvim"                                  # $EDITOR use nvim in terminal
set -x VISUAL "nvim"                                  # $EDITOR use nvim in terminal
if status is-interactive
    set -gx GPG_TTY (tty)
end
set -x FZF_DEFAULT_COMMAND 'fd --type f --hidden --exclude .git'

# VI mode
fish_vi_key_bindings

# Emulates vim's cursor shape behavior
# Set the normal and visual mode cursors to a block
set fish_cursor_default block
# Set the insert mode cursor to a line
set fish_cursor_insert line
# Set the replace mode cursors to an underscore
set fish_cursor_replace_one underscore
set fish_cursor_replace underscore
# Set the external cursor to a line. The external cursor appears when a command is started.
# The cursor shape takes the value of fish_cursor_default when fish_cursor_external is not specified.
set fish_cursor_external line
# The following variable can be used to configure cursor shape in
# visual mode, but due to fish_cursor_default, is redundant here
set fish_cursor_visual block

### END OF VI MODE ###

### FUNCTIONS ###

# y shell wrapper with ability to change directory after yazi exits
function y
	set tmp (mktemp -t "yazi-cwd.XXXXXX")
	command yazi $argv --cwd-file="$tmp"
	if read -z cwd < "$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
		builtin cd -- "$cwd"
	end
	rm -f -- "$tmp"
end

### END OF FUNCTIONS ###


### ALIASES ###

alias ls='eza -la'

#pacman
function cleanup --description 'Remove orphaned packages'
    set -l orphans (pacman -Qtdq 2>/dev/null)

    if test (count $orphans) -gt 0
        sudo pacman -Rns $orphans
    else
        echo "No orphaned packages."
    end
end

function _read_pkg_file
    test -f $argv[1]; or return 0
    sed -n 's/#.*//; s/^[[:space:]]*//; s/[[:space:]]*$//; /./p' $argv[1] | sort -u
end

function pkg-check --description 'Check package drift against dotfiles packages/packages.txt'
    set -l pkg_dir ~/dotfiles/packages
    set -l listed (_read_pkg_file $pkg_dir/packages.txt)
    set -l base (_read_pkg_file $pkg_dir/base.txt)
    set -l explicit (pacman -Qqe | sort -u)
    set -l installed (pacman -Qq | sort -u)

    set -l missing (comm -23 (printf '%s\n' $explicit | psub) (printf '%s\n' $listed $base | sed '/^$/d' | sort -u | psub))
    set -l not_installed (comm -23 (printf '%s\n' $listed | psub) (printf '%s\n' $installed | psub))

    if test (count $missing) -gt 0
        echo "Installed by you but NOT in packages/packages.txt:"
        for pkg in $missing
            echo "  + $pkg"
        end
        echo
        echo "Add them with:"
        echo "  pkg-add $missing"
    end

    if test (count $not_installed) -gt 0
        echo "In packages/packages.txt but NOT installed:"
        for pkg in $not_installed
            echo "  - $pkg"
        end
    end

    if test (count $missing) -eq 0; and test (count $not_installed) -eq 0
        echo "In sync! No package drift detected."
    end
end

function pkg-add --description 'Add package(s) to dotfiles packages/packages.txt'
    if test (count $argv) -eq 0
        echo "Usage: pkg-add <pkg> [pkg...]"
        return 1
    end

    set -l pkg_file ~/dotfiles/packages/packages.txt
    set -l listed (_read_pkg_file $pkg_file)

    for pkg in $argv
        if contains -- $pkg $listed
            echo "Already in packages/packages.txt: $pkg"
        else
            echo $pkg >> $pkg_file
            set -a listed $pkg
            echo "Added to packages/packages.txt: $pkg"
        end
    end
end

function pacup --description 'Update Arch packages'
    sudo pacman -Syu
end

function update-all --description "Update every package manager"

    echo
    echo "==> Pacman"
    sudo pacman -Syu

    echo
    echo "==> Rust toolchain"
    rustup update

    echo
    echo "==> Cargo binstall packages"
    if test -f ~/.cargo/binstall/crates-v1.json
        set -l crates (jq -r '.name' ~/.cargo/binstall/crates-v1.json)
        if test (count $crates) -gt 0
            cargo binstall -y $crates
        end
    end

    echo
    echo "==> Yazi plugins"
    ya pkg upgrade

    # echo
    # echo "==> Mise (global)"
    # mise upgrade --global

    echo
    echo "==> Dotfiles package drift"
    pkg-check

    echo
    echo "Done."

end

alias unlock='sudo rm /var/lib/pacman/db.lck'    # remove pacman lock
alias fzf="fzf --preview 'bat --style=numbers --color=always {}'"

# Color output of ip
alias ip="ip -color"

# confirm before overwriting something
alias cp="cp -i"
alias mv='mv -i'
alias rm='rm -i'

# adding flags
alias df='df -h'  # human-readable sizes

#free
alias free="free -mt" # show sizes in MB

### Add setups for the shell ###
command -q starship; and starship init fish | source

command -q zoxide; and zoxide init fish | source

command -q mise; and mise activate fish | source

# Keychain for ssh-agent
if status is-interactive
    SHELL=/usr/bin/fish keychain add --eval --quiet --immediate --systemd ~/.ssh/id_ed25519 | source
  else
    SHELL=/usr/bin/fish keychain add --eval --quiet --noask ~/.ssh/id_ed25519 | source
end

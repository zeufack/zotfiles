# Written by dev_env_set_up/setup.sh. Rewritten on every run.
# mise puts the right Node/Go/Java/... on PATH for the current directory.
if type -q mise
    if status is-interactive
        mise activate fish | source
    else
        mise activate fish --shims | source
    end
end

# Android SDK command-line tools (env.fish already adds emulator and platform-tools)
if set -q ANDROID_HOME
    fish_add_path -g -a $ANDROID_HOME/cmdline-tools/latest/bin
end

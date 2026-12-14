#!/bin/sh
set -eu

fail() {
    printf '%s\n' "$*" >&2
    exit 1
}

find_brew() {
    command -v brew && return 0
    for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew; do
        if [ -x "$candidate" ]; then
            printf '%s\n' "$candidate"
            return 0
        fi
    done
    return 1
}

[ "$(uname -s)" = Darwin ] || fail 'This setup requires macOS.'

unset CDPATH
cd "$(dirname "$0")/.."
stage=$(mktemp -d ./.setup.XXXXXX)
trap 'rm -rf "$stage"' EXIT
trap 'exit 1' HUP INT TERM

if ! java_home=$(/usr/libexec/java_home -F -v '21+' 2>/dev/null); then
    if ! brew_path=$(find_brew); then
        printf '%s\n' 'Installing Homebrew…'
        curl --fail --silent --show-error --location --retry 3 --connect-timeout 15 \
            --proto '=https' --proto-redir '=https' --output "$stage/homebrew.sh" \
            'https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh'
        /bin/bash "$stage/homebrew.sh"
        brew_path=$(find_brew) || fail 'Homebrew was not found after installation.'
    fi
    brew_prefix=$("$brew_path" --prefix)
    java_home=$brew_prefix/opt/openjdk/libexec/openjdk.jdk/Contents/Home
    if [ ! -x "$java_home/bin/java" ]; then
        java_home=$brew_prefix/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home
        if [ ! -x "$java_home/bin/java" ]; then
            "$brew_path" bundle install --no-upgrade --file Brewfile
        fi
    fi
fi
[ -x "$java_home/bin/java" ] || fail "Java was not found at $java_home."
"$java_home/bin/java" -version

suite_dir=./nand2tetris
tools_dir=$suite_dir/tools
projects_dir=$suite_dir/projects

if [ -e "$tools_dir" ] && [ ! -f "$tools_dir/bin/lib/Simulators.jar" ]; then
    fail "Existing $tools_dir is incomplete. Move it aside and run setup again."
fi
if [ -e "$projects_dir" ] && [ ! -d "$projects_dir" ]; then
    fail "Existing $projects_dir must be a directory."
fi

if [ ! -d "$tools_dir" ] || [ ! -d "$projects_dir" ]; then
    suite_archive=vendor/nand2tetris-2.7.zip
    suite_sha256='22be29e048f1b90f58dc3c211bb870cc21ca4c680b6ecadff5d9db5bb213a8b4'
    [ -f "$suite_archive" ] || fail "The checkout is missing $suite_archive."
    printf '%s\n' 'Unpacking Nand2Tetris 2.7…'
    printf '%s  %s\n' "$suite_sha256" "$suite_archive" | shasum -a 256 -c - ||
        fail 'The Nand2Tetris archive did not match its expected SHA-256.'
    unzip -q "$suite_archive" 'nand2tetris/projects/*' 'nand2tetris/tools/*' \
        -x '*/.DS_Store' -d "$stage"

    mkdir -p "$suite_dir"
    if [ -d "$projects_dir" ]; then
        rsync -r --ignore-existing "$stage/nand2tetris/projects/" "$projects_dir/"
    else
        mv -n "$stage/nand2tetris/projects" "$suite_dir/"
    fi
    if [ ! -d "$tools_dir" ]; then
        chmod u+x "$stage/nand2tetris/tools/"*.sh
        mv -n "$stage/nand2tetris/tools" "$suite_dir/"
    fi
fi

[ -f "$tools_dir/HardwareSimulator.sh" ] || fail "Hardware Simulator was not found in $tools_dir."
chmod u+x "$tools_dir/"*.sh
if [ "${1:-}" = simulator ]; then
    JAVA_HOME="$java_home" PATH="$java_home/bin:$PATH" "$tools_dir/HardwareSimulator.sh"
else
    printf '%s\n' 'Nand2Tetris is ready. Run make simulator to open Hardware Simulator.'
fi

#!/bin/sh
# Copies the template into a new project folder and fills in the mechanical
# placeholders. It leaves {{summary}} and {{layout}} in AGENTS.md for whoever
# knows what the project is.
#
#   scaffold.sh --shape workspace|single --crate NAME --description TEXT
#               [--title TITLE] [--private] [--rust VERSION] DEST
#
# --crate        the first crate's name (for `single`, the package name)
# --description  one line saying what that crate is, ending with a full stop
# --title        the project's name as prose writes it (default: DEST's folder name)
# --private      no licence: `publish = false` and no LICENSE file
# --rust         the Rust version to pin (default: the newest mise knows)

set -eu

shape= crate= description= title= private=0 rust= dest=

while [ $# -gt 0 ]; do
    case "$1" in
        --shape) shape=$2; shift 2 ;;
        --crate) crate=$2; shift 2 ;;
        --description) description=$2; shift 2 ;;
        --title) title=$2; shift 2 ;;
        --rust) rust=$2; shift 2 ;;
        --private) private=1; shift ;;
        -*) echo "unknown option: $1" >&2; exit 2 ;;
        *) dest=$1; shift ;;
    esac
done

case "$shape" in
    workspace | single) ;;
    *) echo "--shape must be workspace or single" >&2; exit 2 ;;
esac
[ -n "$crate" ] || { echo "--crate is required" >&2; exit 2; }
[ -n "$description" ] || { echo "--description is required" >&2; exit 2; }
[ -n "$dest" ] || { echo "a destination folder is required" >&2; exit 2; }
case "$crate" in
    *[!a-z0-9_-]* | [!a-z]*) echo "--crate must be lowercase letters, digits, - and _" >&2; exit 2 ;;
esac
case "$crate$description$title" in
    *'|'*) echo "no | in --crate, --description or --title" >&2; exit 2 ;;
esac

if [ -e "$dest" ] && [ -n "$(command ls -A "$dest")" ]; then
    echo "$dest exists and is not empty" >&2
    exit 1
fi

template=$(cd "$(dirname "$0")" && pwd)/template

[ -n "$rust" ] || rust=$(mise latest rust)
lefthook=$(mise latest lefthook)
just=$(mise latest just)
rust_version=$(printf '%s' "$rust" | cut -d. -f1,2)

mkdir -p "$dest"
dest=$(cd "$dest" && pwd)
[ -n "$title" ] || title=$(basename "$dest")

type_name=$(printf '%s' "$crate" | awk -F'[-_]' '{ for (i = 1; i <= NF; i++) printf "%s%s", toupper(substr($i, 1, 1)), substr($i, 2) }')

cp -R "$template/common/." "$dest/"
mv "$dest/gitignore" "$dest/.gitignore"

if [ "$shape" = workspace ]; then
    cp "$template/workspace/Cargo.toml" "$dest/Cargo.toml"
    mkdir -p "$dest/crates"
    cp -R "$template/workspace/crates/CRATE" "$dest/crates/$crate"
    crate_dir=$dest/crates/$crate
    commands='From the root, for every crate:

```
cargo fmt
cargo clippy --all-targets -- -D warnings
cargo test
```

`-p '"$crate"'` narrows any of them to one crate.'
    shared_dependencies=' A dependency more than one crate
uses goes in `[workspace.dependencies]` at the root, so its version is chosen
once.'
    commit_scope=', scoped by crate when a change
touches only one (`feat('"$crate"'): ...`)'
else
    cp -R "$template/single/." "$dest/"
    crate_dir=$dest
    commands='```
cargo fmt
cargo clippy --all-targets -- -D warnings
cargo test
```'
    shared_dependencies=
    commit_scope=
fi
rm -f "$crate_dir/tests/.gitkeep"

if [ "$private" = 1 ]; then
    rm "$dest/LICENSE"
    license_line='publish = false'
    license_inherit='publish.workspace = true'
else
    license_line='license = "MIT"'
    license_inherit='license.workspace = true'
fi

cat > "$dest/mise.toml" <<EOF
[tools]
rust = "$rust"
lefthook = "$lefthook"
just = "$just"
EOF

fill() {
    awk -v key="$2" -v value="$3" '
        BEGIN { token = "{{" key "}}" }
        {
            while ((at = index($0, token)) > 0)
                $0 = substr($0, 1, at - 1) value substr($0, at + length(token))
            print
        }
    ' "$1" > "$1.filled"
    command cat "$1.filled" > "$1"
    rm "$1.filled"
}

find "$dest" -type f ! -path '*/.git/*' | while read -r file; do
    fill "$file" Project "$title"
    fill "$file" crate "$crate"
    fill "$file" Crate "$type_name"
    fill "$file" crate_description "$description"
    fill "$file" rust_version "$rust_version"
    fill "$file" license_line "$license_line"
    fill "$file" license_inherit "$license_inherit"
    fill "$file" year "$(date +%Y)"
    fill "$file" commands "$commands"
    fill "$file" shared_dependencies "$shared_dependencies"
    fill "$file" commit_scope "$commit_scope"
done

chmod +x "$dest/.claude/hooks/confirm-cargo-toml.sh"

echo "Scaffolded $shape project in $dest"
echo "Still to fill in: {{summary}} and {{layout}} in AGENTS.md"

#!/bin/sh
set -eu

prefix=$(opam var prefix)
dest=/runtime
mkdir -p "$dest/bin" "$dest/lib"

# Dune discovers the OCaml tools by name. Some installed names are symlinks.
for tool in dune melc melppx refmt ocamlc ocamlopt ocamldep ocamlobjinfo ocamlrun; do
    cp -L "$prefix/bin/$tool" "$dest/bin/"
    test -x "$dest/bin/$tool"
done
strip --strip-debug "$dest"/bin/*

cp -R "$prefix/lib/ocaml" "$prefix/lib/melange" "$prefix/lib/melange-jest" "$dest/lib/"
# The runner emits JS and invokes a prebuilt PPX. It neither links OCaml
# executables nor uses editor annotations.
find "$dest/lib" -type f \( \
    -name '*.a' -o -name '*.cmx' -o -name '*.cmxa' -o -name '*.cmxs' -o \
    -name '*.cma' -o -name '*.cmt' -o -name '*.cmti' \
\) -delete

# Informational inventory for reviewing toolchain upgrades.
if opam show --list-files ocaml-base-compiler dune reason melange melange-jest > /tmp/toolchain-inventory; then
    echo 'Installed toolchain files omitted from the runtime image:'
    count=0
    while IFS= read -r installed; do
        case "$installed" in "$prefix"/*) ;; *) continue ;; esac
        [ -f "$installed" ] || continue
        count=$((count + 1))
        staged="$dest/${installed#"$prefix"/}"
        if [ ! -e "$staged" ] && [ ! -L "$staged" ]; then
            printf '%s\n' "$installed"
        fi
    done < /tmp/toolchain-inventory
    printf 'Toolchain inventory checked %s files under %s\n' "$count" "$prefix"
else
    echo 'Could not list installed toolchain files' >&2
fi

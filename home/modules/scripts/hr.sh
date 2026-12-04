cmd="${1:?enter command}"
shift

shopt -s nullglob
matches=(/nix/store/*/bin/"$cmd")

if (( ${#matches[@]} == 0 )); then
    echo "not found in /nix/store: $cmd" >&2
    exit 127
fi

latest=$(stat -c '%Z %n' "${matches[@]}" | sort -rn | head -n1 | cut -d' ' -f2-)

exec "$latest" "$@"

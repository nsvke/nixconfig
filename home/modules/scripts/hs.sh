if (( $# == 0 )); then
    echo "usage: $0 <binary> [binary ...] [-c command ...]" >&2
    exit 1
fi

shopt -s nullglob

targets=()
passthrough=()

while (( $# > 0 )); do
    case "$1" in
        -c|--command|--)
            passthrough=("$@")
            break
            ;;
        *)
            cmd="$1"
            shift
            matches=(/nix/store/*/bin/"$cmd")

            if (( ${#matches[@]} == 0 )); then
                echo "not found in /nix/store: $cmd" >&2
                exit 127
            fi

            latest=$(stat -c '%Z %n' "${matches[@]}" | sort -rn | head -n1 | cut -d' ' -f2-)
            targets+=("${latest%/bin/*}")
            ;;
    esac
done

if (( ${#targets[@]} == 0 )); then
    echo "usage: $0 <binary> [binary ...] [-c command ...]" >&2
    exit 1
fi

exec nix shell "${targets[@]}" "${passthrough[@]}"

function lss --description 'List sizes in MB of everything in the current folder, biggest last'
    find . -mindepth 1 -maxdepth 1 -exec du -s --apparent-size -B1 {} + \
        | sort -n \
        | awk -F'\t' '{ sub(/^\.\//, "", $2); printf "%10.2f MB  %s\n", $1 / 1048576, $2 }'
end

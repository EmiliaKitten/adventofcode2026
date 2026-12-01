#!/bin/bash

file="${1}"
declare -A numbers
tmpfile=$(mktemp)

while IFS= read -r line; do
    if [[ -v numbers["$line"] ]]; then
        ((numbers["$line"]++))
    else
        numbers["$line"]=1
    fi
done < "$file"

for key in "${!numbers[@]}"; do
    printf "%s %s\n" "$key" "${numbers[$key]}"
done | sort -k2,2nr >> "${tmpfile}"

calculate() {
    result=$(
        "$1" -n 3 "$tmpfile" |
        sed 's/[0-9]*$//' |
        tr '\n' '*' |
        sed 's/\s//g; s/\*$//'
    )

    echo "$result"
}

min=$(calculate tail | bc)
max=$(calculate head | bc)

echo "Min: $min"
echo "Max: $max"

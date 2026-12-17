#!/bin/bash

# checking if N is a positive integer
if ! [[ "$1" =~ ^[1-9][0-9]*$ ]]; then
	echo "Usage: $0 <number_of_instances>"
	exit 1
fi

N=$1

# launch n instances
echo "Launching  $N instances..."
for i in $(seq 1 "$N"); do
	incus launch images:ubuntu/24.04 "node$i" > /dev/null
done

# wait for each to get ip address and print table

echo ""
printf "%-12s %-15s\n" "NAME" "IPV4"
printf "%-12s %-15s\n" "----" "----"

for i in $(seq 1 "$N"); do
	NAME="node$i"
	IP=""
	#poll until an ipv4 address appears
	while [ -z "$IP" ]; do
		IP=$(incus list "^${NAME}$" --format csv -c 4 | cut -d' ' -f1)
		[ -z "$IP" ] && sleep 0.5
	done
	printf "%-12s %-15s\n" "$NAME" "$IP"
done


#!/bin/bash

for host in `cat inventory`
do
	echo "############# deploying on $host ###########"
	scp websetup.sh ibrahim@$host:/tmp/
	ssh ibrahim@$host sudo /tmp/websetup.sh $1 $2
done

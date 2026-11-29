#!/bin/bash

# 1. varijable
URL=$1
ART_NAME=$2
TEMPDIR="/tmp/webfiles"

echo "URL je: $URL"
echo "ART_NAME je: $ART_NAME"

# 2. koji je OS?
yum --help &> /dev/null

if [ $? -eq 0 ]
then
    echo "Ovo je CentOS i instaliram centos pakete"
    PACKAGE="httpd wget unzip"
    SVC="httpd"
    yum install $PACKAGE -y
else
    echo "Ovo je Ubuntu i instaliram Ubuntu pakete"
    PACKAGE="apache2 wget unzip"
    SVC="apache2"
    apt update
    apt install $PACKAGE -y
fi 

systemctl start $SVC
systemctl enable $SVC
systemctl status $SVC
mkdir -p $TEMPDIR 
cd $TEMPDIR
wget $URL 
unzip $ART_NAME.zip
cp -r  $ART_NAME/* /var/www/html/
systemctl restart $SVC
rm -rf "$TEMPDIR"

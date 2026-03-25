#!/bin/bash

echo "Fetching Unraid release data..."
JSON_DATA=$(curl -s https://releases.unraid.net/usb-creator)

if [ -z "$JSON_DATA" ]; then
    echo "Error: Could not fetch data."
    exit 1
fi


STABLES=$(echo "$JSON_DATA" | jq -r '.os_list[] | select(.url != null) | {name, url} | @base64' | head -n 4)

# Beta: Reach into the 'Next Branch' subitems
BETA=$(echo "$JSON_DATA" | jq -r '.os_list[] | select(.subitems) | .subitems[0] | {name, url} | @base64')

# Combine them into an array
CHOICES=($STABLES $BETA)


# Lists four stable and one beta, if available
echo "------------------------------------------"
echo "Available Unraid Versions:"
echo "------------------------------------------"


count=1
for row in "${CHOICES[@]}"; do
    _decode() {
        echo ${1} | base64 --decode | jq -r ${2}
    }
    NAME=$(_decode "$row" ".name")
    echo "$count) $NAME"
    count=$((count + 1))
done


echo "------------------------------------------"
read -p "Select a version to download (1-5): " CHOICE_NUM


if [[ ! "$CHOICE_NUM" =~ ^[1-5]$ ]]; then
    echo "Invalid selection. Exiting."
    exit 1
fi


SELECTED_ROW=${CHOICES[$((CHOICE_NUM-1))]}
DOWNLOAD_URL=$(echo $SELECTED_ROW | base64 --decode | jq -r '.url')
FILE_NAME=$(echo $SELECTED_ROW | base64 --decode | jq -r '.name' | tr ' ' '_').zip


echo "Downloading $FILE_NAME..."
curl -L -o "$FILE_NAME" "$DOWNLOAD_URL"

echo "Download complete: $FILE_NAME"




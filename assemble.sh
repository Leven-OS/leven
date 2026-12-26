#!/bin/bash
# Clones all repositories next to each other and links them into one tree. Args: [source, default GitHub]
set -e
cd "$(dirname "$0")"; from=${1:-https://github.com/Leven-OS}
mkdir -p repos tree/tools tree/docs
for r in $(awk '{split($2, p, "/"); print p[1]}' layout.txt | sort -u); do
    [ -d "repos/$r" ] || git clone -q "$from/$r.git" "repos/$r"
done
cp CMakeLists.txt tree/; mkdir -p tree/apps; cp apps/CMakeLists.txt apps/README.md tree/apps/
cp -r tools/. tree/tools/
while read -r to source; do
    mkdir -p "tree/$(dirname "$to")"; ln -sfn "$PWD/repos/$source" "tree/$to"
done < layout.txt
echo "Assembled in $PWD/tree"

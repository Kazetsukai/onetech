#!/usr/bin/env bash
# Free Workers allow 20,000 files per deployment, so each site gets only its own data.
set -euo pipefail
cd "$(dirname "$0")"
public=../public
rm -rf out
mkdir -p out/main out/edge

shared=(index.html dist favicons)
for site in main edge; do
  for f in "${shared[@]}"; do cp -R "$public/$f" "out/$site/"; done
done

rsync -a --exclude pretty-json "$public/static" out/main/
cp "$public/robots.txt" "$public/sitemap.xml" "$public"/google*.html out/main/
rsync -a --exclude pretty-json "$public/static-edge" out/edge/

for site in main edge; do
  echo "$site: $(find "out/$site" -type f | wc -l | tr -d ' ') files"
done

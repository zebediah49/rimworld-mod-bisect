#!/bin/bash

#SETUP: 
#Must have a git rep
#master branch should have the full correct ModsConfig file
#Script will add each mod one at a time for bisection

#Check that we're in a repo, make one if not
git rev-parse --is-inside-work-tree || git init

git rev-parse --verify master || git checkout -b master

if [[ "$(git rev-parse --abbrev-ref HEAD)" != "master" ]]; then
	git status
	echo "ERROR: not currently on master branch."
	echo "Not fixing automatically to avoid breaking existing config."
	exit 1
fi

#Add the current mods config
git add ModsConfig.xml
git commit -m "Starting ModsConfig"

#Setup the fresh/clean branch
git branch -D clean
git checkout -b clean

#Remove all mods from config
sed -i '/ludeon/p;/li/d' ModsConfig.xml
git add ModsConfig.xml
git commit -m "Clear ModsConfig.xml"

git branch -D testing
git checkout -b testing

while git diff HEAD master | grep '^+ ' >/dev/null; do
	patch="$(git diff HEAD master ModsConfig.xml | sed -n '0,/^+ /p;/^+ /,/^ /{/^ /{p;q}}' | sed 's/,[0-9]* /,4 /;s/,[0-9]* @/,5 @/')"
	echo "$patch" | git apply
	git commit -am "Enable mod $(echo "$patch" | grep '^+ ' | sed 's/^.*<li>//;s/<\/li>//')"
done

echo "Starting bisect."
echo 'Test each version, and use `git bisect good` to mark versions as good, and `git bisect bad` to mark them as bad.  If for some reason a version cannot be tested, use `git bisect skip` to skip it.'
echo 'use `git bisect reset` to quit'

git bisect start testing clean

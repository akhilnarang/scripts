#!/usr/bin/env bash
#    Copy a ssh key to Github
#    Copyright (C) 2015 Christoph "criztovyl" Schulz
#    Copyright (C) 2018 Harsh "msfjarvis" Shandilya
#    SDPX-License-Identifier: WTFPL

# GitHub stopped accepting account passwords for API calls in 2020, so the key is
# uploaded with the GitHub CLI (gh), which takes care of login, 2FA and tokens.

DEFAULT_KEY="$HOME/.ssh/id_ed25519.pub"

case "$1" in
    -h | --help | help)
        echo "Usage: ./ssh-copy-id-github [username] [pub_key_file]"
        echo "Adds pub_key_file (default: $DEFAULT_KEY) to your GitHub account's SSH keys using gh."
        echo "If username is given, it must be the account gh is logged in to."
        echo "With confirmation, a non-existing public key file kicks off ssh-keygen."
        exit
        ;;
esac

username="$1"
key_file="${2:-$DEFAULT_KEY}"

if ! command -v gh > /dev/null; then
    echo "The GitHub CLI (gh) is needed: https://cli.github.com"
    exit 1
fi

if [ ! -e "$key_file" ]; then
    read -rp "SSH key file doesn't exist: $key_file, do you want to generate it (y/n)?: "
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        ssh-keygen -t ed25519 -f "${key_file%.pub}" || exit 1
        # Never upload the private half.
        key_file="${key_file%.pub}.pub"
    else
        echo "Need SSH key file to upload, e.g. $DEFAULT_KEY"
        exit 1
    fi
fi

# Adding keys needs the admin:public_key scope.
if ! gh auth status > /dev/null 2>&1; then
    gh auth login -s admin:public_key || exit 1
fi

if [ -n "$username" ]; then
    login="$(gh api user -q .login)" || exit 1
    if [ "$login" != "$username" ]; then
        echo "gh is logged in as $login, not $username. Switch accounts with 'gh auth switch' or 'gh auth login' first."
        exit 1
    fi
fi

gh ssh-key add "$key_file" --title "$(id -un)@$HOSTNAME" || exit 1
echo "Success."

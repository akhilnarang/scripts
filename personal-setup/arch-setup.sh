#!/usr/bin/env sh

git config --global user.name "Akhil Narang"
git config --global user.email "akhilnarang.1999@gmail.com"
git config --global credential.helper "cache --timeout=7200"
printf '\n' | tee -a ~/.bashrc
echo "source ~/scripts/functions" >> ~/.bashrc
echo "onLogin" >> ~/.bashrc
sudo pacman -S --needed --noconfirm figlet fortune-mod github-cli
# byobu is only in the AUR
if command -v paru > /dev/null 2>&1; then
    paru -S --needed --noconfirm byobu
elif command -v yay > /dev/null 2>&1; then
    yay -S --needed --noconfirm byobu
else
    echo "Install byobu from the AUR (no paru or yay found)"
fi

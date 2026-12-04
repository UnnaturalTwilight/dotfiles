#!/usr/bin/zsh
# Script to produce the custom user socket files needed to not have ~/.gnugp

# Print an error message and exit
function exitmessage() { echo $@; exit 1 }

# Move FILE to FILE.bak
function backupfile() { mv -T "$1" "$1.bak" 2>/dev/null }

[[ -n "${XDG_CONFIG_HOME}" ]] || exitmessage "Error: \$XDG_CONFIG_HOME is not set"
[[ -n "${XDG_DATA_HOME}" ]] || exitmessage "Error: \$XDG_DATA_HOME is not set"

dotfiles=${DOTFILES_REPO:-"$HOME/dotfiles"}
builtin cd "${dotfiles}" || exitmessage "Error: Set \$DOTFILES_REPO if the repo isn't at ~/dotfiles"

mkdir -p "${XDG_CONFIG_HOME}/environment.d"
ln -sfbr --suffix=.bak --target-directory="${XDG_CONFIG_HOME}/environment.d" ./environment.d/20-gnupg.conf

source "${XDG_CONFIG_HOME}/environment.d/20-gnupg.conf" ||
  exitmessage "Error: Failed to read \$GNUPGHOME from \$XDG_CONFIG_HOME/environment.d/20-gnupg.conf"
export GNUPGHOME

echo "Setting up GPG systemd user socket files..."
echo "GNUPGHOME: ${GNUPGHOME}"
mkdir -p --mode=700 "${GNUPGHOME}"

socketdir=$(gpgconf --list-dirs socketdir | sed s/'\/run\/user\/.*\/gnupg'/'%t\/gnupg'/)
echo "Socket directory: ${socketdir}"
mkdir -p "${XDG_CONFIG_HOME}/systemd/user"

# Not needed with as GNUPGHOME is set by environment.d/20-gnupg.conf
#mkdir -p "${XDG_CONFIG_HOME}/systemd/user/gpg-agent.service.d"
#backupfile "${XDG_CONFIG_HOME}/systemd/user/gpg-agent.service.d/override.conf"
#cat << EOF > "${XDG_CONFIG_HOME}/systemd/user/gpg-agent.service.d/override.conf"
#[Service]
#Environment="GNUPGHOME=%h/.local/share/gnupg"
#EOF

backupfile "${XDG_CONFIG_HOME}/systemd/user/gpg-agent.socket"
cat << EOF > "${XDG_CONFIG_HOME}/systemd/user/gpg-agent.socket"
[Unit]
Description=GnuPG cryptographic agent and passphrase cache
Documentation=man:gpg-agent(1)

[Socket]
ListenStream=${socketdir}/S.gpg-agent
FileDescriptorName=std
SocketMode=0600
DirectoryMode=0700
EOF

backupfile "${XDG_CONFIG_HOME}/systemd/user/gpg-agent-ssh.socket"
cat << EOF > "${XDG_CONFIG_HOME}/systemd/user/gpg-agent-ssh.socket"
[Unit]
Description=GnuPG cryptographic agent (ssh-agent emulation)
Documentation=man:gpg-agent(1) man:ssh-add(1) man:ssh-agent(1) man:ssh(1)

[Socket]
ListenStream=${socketdir}/S.gpg-agent.ssh
FileDescriptorName=ssh
Service=gpg-agent.service
SocketMode=0600
DirectoryMode=0700
EOF

backupfile "${XDG_CONFIG_HOME}/systemd/user/gpg-agent-extra.socket"
cat << EOF > "${XDG_CONFIG_HOME}/systemd/user/gpg-agent-extra.socket"
[Unit]
Description=GnuPG cryptographic agent and passphrase cache (restricted)
Documentation=man:gpg-agent(1)

[Socket]
ListenStream=${socketdir}/S.gpg-agent.browser
FileDescriptorName=extra
Service=gpg-agent.service
SocketMode=0600
DirectoryMode=0700
EOF

backupfile "${XDG_CONFIG_HOME}/systemd/user/gpg-agent-browser.socket"
cat << EOF > "${XDG_CONFIG_HOME}/systemd/user/gpg-agent-browser.socket"
[Unit]
Description=GnuPG cryptographic agent and passphrase cache (access for web browsers)
Documentation=man:gpg-agent(1)

[Socket]
ListenStream=${socketdir}/S.gpg-agent.browser
FileDescriptorName=browser
Service=gpg-agent.service
SocketMode=0600
DirectoryMode=0700
EOF

backupfile "${XDG_CONFIG_HOME}/systemd/user/dirmngr.socket"
cat << EOF > "${XDG_CONFIG_HOME}/systemd/user/dirmngr.socket"
[Unit]
Description=GnuPG network certificate management daemon
Documentation=man:dirmngr(8)

[Socket]
ListenStream=${socketdir}/S.dirmngr
SocketMode=0600
DirectoryMode=0700
EOF

backupfile "${XDG_CONFIG_HOME}/systemd/user/keyboxd.socket"
cat << EOF > "${XDG_CONFIG_HOME}/systemd/user/keyboxd.socket"
[Unit]
Description=GnuPG public key management service
Documentation=man:keyboxd(8)

[Socket]
ListenStream=${socketdir}/S.keyboxd
FileDescriptorName=std
SocketMode=0600
DirectoryMode=0700
EOF

echo "Reloading systemd user daemon..."
systemctl --user daemon-reload

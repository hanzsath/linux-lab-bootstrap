# Linux Lab Bootstrap

A lightweight, reusable Linux environment for learning, development and system administration.

## Supported environments

- Ubuntu
- Debian
- Podman containers
- Virtual machines
- VPS instances

## Features

- Essential Linux command-line tools
- Vim configuration and syntax highlighting
- Bash configuration and completion
- Zsh syntax highlighting and autosuggestions
- Common aliases
- Automatic configuration backups
- Repeatable installation

## Installation

```bash
git clone https://github.com/hanzsath/linux-lab-bootstrap.git
cd linux-lab-bootstrap
bash bootstrap.sh
```

## Aliases

| Alias | Command |
|---|---|
| c | clear |
| cls | clear |
| ll | ls -lah |
| .. | cd .. |

## Configuration

Managed configuration files are stored in `~/.config/linux-lab/`.

Existing configuration files are backed up before changes.

## Purpose

Maintain a consistent Linux learning environment across containers, virtual machines and servers.

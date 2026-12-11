# dotfiles-arch

Run install.sh as normal user to setup correctly
```
./install.sh
```

`system/` holds files for outside `$HOME` (mirrors `/`). `install.sh` copies them
with `sudo install`, not symlinks. Currently: `libvirt-docker-forward` and its
systemd unit, which lets libvirt guests pass Docker's iptables FORWARD DROP policy.

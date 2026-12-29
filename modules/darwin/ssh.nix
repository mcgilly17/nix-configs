# Remote Login (Apple's sshd) on every Mac. Otherwise it is only a System
# Settings toggle, and toggling other Sharing services can leave it off.
_: {
  services.openssh.enable = true;
}

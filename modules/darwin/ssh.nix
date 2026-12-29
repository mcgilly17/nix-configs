# Remote Login (Apple's sshd) on every Mac. Otherwise it is only a System
# Settings toggle, and toggling other Sharing services can leave it off.
_: {
  services.openssh.enable = true;

  # Every Mac gets this same key from sops, so each can log in to the others.
  users.users.michael.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBFQw+cplA8qGmFUbWJ3cXi4DT0oTG0WiLn/OoGjV7T/ michael"
  ];
}

{ ... }:

{
  programs.rex = {
    enable = true;
    # ~/.ssh/config isn't managed by home-manager. The guard is added to it by
    # running `rex terminfo setup` once instead.
    sshGuard = false;
  };
}

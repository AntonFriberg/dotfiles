{...}: {
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        AddKeysToAgent = "yes";
        Compression = false;
        ControlMaster = "auto";
        ControlPath = "~/.ssh/master-%r@%n:%p";
        ControlPersist = "10m";
        ForwardAgent = false;
        ForwardX11 = false;
        HashKnownHosts = false;
        ServerAliveCountMax = 3;
        ServerAliveInterval = 25;
        SetEnv.TERM = "xterm-256color";
        UserKnownHostsFile = "~/.ssh/known_hosts";
      };
    };
    includes = [
      "config.d/*"
    ];
  };

  # SSH Agent systemd user service
  services.ssh-agent.enable = true;
}

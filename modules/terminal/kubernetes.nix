{
  pkgs,
  pkgs-stable,
  lib,
  ...
}: let
  my-kubernetes-helm = with pkgs;
  # https://nixos.wiki/wiki/Helm_and_Helmfile
    wrapHelm kubernetes-helm {
      plugins = with pkgs.kubernetes-helmPlugins; [
        helm-secrets
        helm-diff
        helm-s3
        helm-git
      ];
    };

  my-helmfile = pkgs.helmfile-wrapped.override {
    inherit (my-kubernetes-helm) pluginsDir;
  };
in {
  # Add packages
  home.packages = lib.mkMerge [
    (with pkgs; [
      fluxcd
      k3d
      kind
      kubeconform
      kubectl
      kubectl-cnpg
      kubectl-explore
      kubectl-images
      kubectl-neat
      kubectl-node-shell
      kubectl-tree
      kubectl-view-allocations
      kubectl-view-secret
      kubectx
      mkcert
      my-kubernetes-helm
      my-helmfile
      kubeseal
      vault-bin
    ])
    # Unstable's Go 1.27 build hangs in kubectl-validate's checkPhase.
    [pkgs-stable.kubectl-validate]
  ];

  programs.k9s = {
    enable = true;
    settings = {
      ui = {
        enableMouse = true;
      };
    };
  };
}

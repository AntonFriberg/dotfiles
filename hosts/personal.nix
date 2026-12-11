{...}: {
  # Switch directly to the personal flake output when running `hms`
  programs.fish.shellAliases.hms = "home-manager switch --flake ~/.config/home-manager#personal";
}

{
  config,
  lib,
  pkgs,
  ...
}: let
  fish_start_logic = ''
    case $- in
      *i*)
        if [ -z "''${BASH_EXECUTION_STRING:-}" ] \
          && [ "$(ps --no-header --pid="$PPID" --format=comm 2>/dev/null)" != "fish" ] \
          && [ -x "$HOME/.nix-profile/bin/fish" ]; then
          export PATH="$HOME/.nix-profile/bin:$PATH"
          exec "$HOME/.nix-profile/bin/fish"
        fi
        ;;
    esac
  '';
in {
  # Work-specific packages
  home.packages = lib.mkMerge [
    (with pkgs; [
      aws-signing-helper
      clickhouse
      jira-cli-go
    ])
  ];

  # Bash/Zsh fallback workaround since `chsh -s` is not persisted on company laptop
  home.file = {
    ".bashrc".text = fish_start_logic;
    ".zshrc".text = fish_start_logic;
  };

  # Use host OpenSSH for GSSAPIKeyExchange support required at work, while
  # keeping Nix's up-to-date gitFull configured to invoke /usr/bin/ssh.
  # https://github.com/nix-community/home-manager/issues/4763#issuecomment-1986996921
  programs.git = {
    settings.core.sshCommand = "/usr/bin/ssh";
    includes =
      map (url: {
        condition = "hasconfig:remote.*.url:${url}";
        contents.user.email = "anton.frost@axis.com";
      }) [
        "ssh://*@*.*.axis.com:*/**"
        "git@github.com:axteams-one/**"
        "https://github.com/axteams-one/**"
      ];
  };
  programs.ssh.package = lib.mkForce pkgs.emptyDirectory;

  # Work Jira helper function and alias
  programs.fish = {
    functions.fast_jira_create_issue = ''
      # Creates a Jira issue quickly by selecting an epic, issue type, and components using interactive prompts.

      # Configuration: Set your project key and available components here.
      set project_key "DDM" # Project key, replace "DDM" with your actual project key.
      set available_components "Data Management" "Data Analysis" "Data Governance" "Support" "Visualizations" "Mopo" "IDD Core"
      set issue_types "Story" "Task" "Bug"

      # Select an epic from the list of epics in progress using fzf for filtering and selection.
      set selected_epic (jira epic list --project $project_key --plain --no-headers --table --status "In progress" | awk 'BEGIN{FS="\t"}{print $2 " " $3 " " $4}' | fzf --prompt="Select Epic: ")
      set epic_key (echo $selected_epic | awk '{print $1}')

      if test -z "$epic_key"
          echo "No epic selected, exiting..."
          return 1
      end

      echo "Selected Epic ID: $epic_key"

      # Let the user select the issue type with fzf.
      set issue_type (printf '%s\n' $issue_types | fzf --prompt="Select Issue Type: ")

      if test -z "$issue_type"
          echo "No issue type selected, exiting..."
          return 1
      end

      echo "Selected Issue Type: $issue_type"

      # Allow the user to select one or more components for the issue.
      set selected_components (printf '%s\n' $available_components | fzf --multi --prompt="Select Components (TAB for multiple): ")

      if test -z "$selected_components"
          echo "No components selected, exiting..."
          return 1
      end

      # Format the selected components for the Jira issue creation command.
      set -l component_args
      for comp in $selected_components
          set -a component_args --component $comp
      end
      echo "Selected Components: $selected_components"

      # Execute the command to create the Jira issue.
      jira issue create --project $project_key --type $issue_type $component_args --parent $epic_key
    '';
    shellAliases.jci = "fast_jira_create_issue";
  };

  # Work Firefox search engine
  programs.firefox.profiles.dev-edition-default.search.engines."Goalie" = {
    icon = "https://go.se.axis.com/favicon.ico";
    updateInterval = 24 * 60 * 60 * 1000;
    urls = [{template = "https://go.se.axis.com/{searchTerms}";}];
    definedAliases = ["@go"];
  };

  # Work SOPS secrets (Jira, Confluence, internal UV index)
  sops = {
    secrets = {
      jira_personal_token = {};
      confluence_personal_token = {};
      jira_url = {};
      jira_username = {};
      jira_projects_filter = {};
      confluence_url = {};
      confluence_spaces_filter = {};
      uv_index_url = {};
    };

    templates."secrets.env".content = ''
      JIRA_PERSONAL_TOKEN="${config.sops.placeholder.jira_personal_token}"
      CONFLUENCE_TOKEN="${config.sops.placeholder.confluence_personal_token}"
      JIRA_URL="${config.sops.placeholder.jira_url}"
      JIRA_USERNAME="${config.sops.placeholder.jira_username}"
      JIRA_PROJECTS_FILTER="${config.sops.placeholder.jira_projects_filter}"
      CONFLUENCE_URL="${config.sops.placeholder.confluence_url}"
      CONFLUENCE_SPACES_FILTER="${config.sops.placeholder.confluence_spaces_filter}"
      UV_INDEX_URL="${config.sops.placeholder.uv_index_url}"
    '';
  };
}

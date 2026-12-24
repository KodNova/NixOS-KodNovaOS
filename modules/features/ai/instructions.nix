_: {
  # One set of personal rules for every coding agent on every machine kodnova uses.
  # Named instructions.md here so agents working in this repo don't mistake it
  # for this project's own AGENTS.md.
  flake.nixosModules.kodnova = _: {
    my.users.kodnova.home.home.file = {
      ".claude/CLAUDE.md".source = ./instructions.md;
      ".codex/AGENTS.md".source = ./instructions.md;
      ".config/opencode/AGENTS.md".source = ./instructions.md;
    };
  };
}

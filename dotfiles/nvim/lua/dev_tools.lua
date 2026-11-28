return {
  ["formatters"] = {
    ["bash"] = {
      "shfmt"
    },
    ["css"] = {
      "prettier"
    },
    ["html"] = {
      "prettier"
    },
    ["javascript"] = {
      "prettier"
    },
    ["javascriptreact"] = {
      "prettier"
    },
    ["json"] = {
      "prettier"
    },
    ["lua"] = {
      "stylua"
    },
    ["markdown"] = {
      "prettier"
    },
    ["nix"] = {
      "nixfmt"
    },
    ["python"] = {
      "ruff_format"
    },
    ["sh"] = {
      "shfmt"
    },
    ["toml"] = {
      "taplo"
    },
    ["typescript"] = {
      "prettier"
    },
    ["typescriptreact"] = {
      "prettier"
    },
    ["yaml"] = {
      "prettier"
    }
  },
  ["linters"] = {
    ["bash"] = {
      "shellcheck"
    },
    ["dockerfile"] = {
      "hadolint"
    },
    ["nix"] = {
      "statix",
      "deadnix"
    },
    ["sh"] = {
      "shellcheck"
    },
    ["yaml"] = {
      "yamllint"
    }
  }
}
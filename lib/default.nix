{ inputs, ... }:
inputs.nixpkgs.lib.extend (
  _final: prev: {
    maintainers = prev.maintainers // {
      AnilChinchawaleXDC = {
        github = "AnilChinchawaleXDC";
        githubId = 270199611;
        name = "Anil Chinchawale";
      };
    };
  }
)

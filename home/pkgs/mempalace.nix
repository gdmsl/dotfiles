# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  pkgs/mempalace.nix — mempalace package definition                         ║
# ╚══════════════════════════════════════════════════════════════════════════════╝
#
# Not in nixpkgs, so it's built from PyPI here. In its own file so both the
# desktop and headless profiles get the same derivation.
#
#   import ./pkgs/mempalace.nix { inherit pkgs lib; }

{ pkgs, lib }:

let
  # The test suites of chromadb and of its dependency
  # opentelemetry-instrumentation-fastapi fail on current nixpkgs: chromadb's
  # because pytest-xdist crashes with pytest 9, the other on span count
  # assertions against the newer fastapi. Both libraries build and import fine,
  # so only their tests are skipped.
  # shortcut: drop once the nixpkgs builds pass again.
  python3Packages = pkgs.python3Packages.overrideScope (_: prev: {
    chromadb = prev.chromadb.overridePythonAttrs { doCheck = false; };
    opentelemetry-instrumentation-fastapi =
      prev.opentelemetry-instrumentation-fastapi.overridePythonAttrs { doCheck = false; };
  });
in
python3Packages.buildPythonApplication rec {
  pname = "mempalace";
  version = "3.3.3";
  pyproject = true;  # tells nix the project uses pyproject.toml + PEP 517

  src = pkgs.fetchPypi {
    inherit pname version;
    hash = "sha256-ttMVcabQIb7kKOQBmO61xXQohfsXLSSDvbtjoaFFhIc=";
  };

  # hatchling is the build backend declared in mempalace's pyproject.toml.
  build-system = [ python3Packages.hatchling ];

  # Runtime dependencies. tomli is only needed on Python <3.11, and our
  # pkgs.python3 is newer than that, so we can skip it.
  dependencies = with python3Packages; [
    chromadb
    pyyaml
  ];

  # Sanity-check the build by importing the top-level module.
  pythonImportsCheck = [ "mempalace" ];

  meta = {
    description = "Local-first AI memory system with semantic search";
    homepage = "https://github.com/mempalace/mempalace";
    license = lib.licenses.mit;
    mainProgram = "mempalace";
  };
}

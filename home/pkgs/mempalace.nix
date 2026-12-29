# Not in nixpkgs, so it's built from PyPI here.

{ pkgs, lib }:

let
  # The test suites of chromadb and of its dependency
  # opentelemetry-instrumentation-fastapi fail on current nixpkgs: chromadb's
  # because pytest-xdist crashes with pytest 9, the other on span count
  # assertions against the newer fastapi. Both libraries build and import fine,
  # so only their tests are skipped.
  # shortcut: drop once the nixpkgs builds pass again.
  python3Packages = pkgs.python3Packages.overrideScope (
    _: prev: {
      chromadb = prev.chromadb.overridePythonAttrs { doCheck = false; };
      opentelemetry-instrumentation-fastapi =
        prev.opentelemetry-instrumentation-fastapi.overridePythonAttrs
          { doCheck = false; };
    }
  );
in
python3Packages.buildPythonApplication rec {
  pname = "mempalace";
  version = "3.3.3";
  pyproject = true;

  src = pkgs.fetchPypi {
    inherit pname version;
    hash = "sha256-ttMVcabQIb7kKOQBmO61xXQohfsXLSSDvbtjoaFFhIc=";
  };

  build-system = [ python3Packages.hatchling ];

  # tomli is only needed on Python <3.11.
  dependencies = with python3Packages; [
    chromadb
    pyyaml
  ];

  pythonImportsCheck = [ "mempalace" ];

  meta = {
    description = "Local-first AI memory system with semantic search";
    homepage = "https://github.com/mempalace/mempalace";
    license = lib.licenses.mit;
    mainProgram = "mempalace";
  };
}

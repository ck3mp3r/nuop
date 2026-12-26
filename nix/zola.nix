# Zola-only shell for the docs site
{
  pkgs,
  zola,
}:
pkgs.mkShellNoCC {
  name = "nuop-zola";

  buildInputs = [
    zola
  ];

  shellHook = ''
    echo "nuop zola shell"
    echo "Zola: $(zola --version)"
  '';
}

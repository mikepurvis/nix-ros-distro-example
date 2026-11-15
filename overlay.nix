# The nixpkgs overlay this repo contributes, given nix-ros-overlay's flake
# output `lib`. Goes after nix-ros-overlay's own overlay.
rosLib: final: prev: prev.lib.composeManyExtensions [
  # banana: our packages layered on the bundled jazzy, under a name of our
  # own, so rosPackages.jazzy stays upstream's and both can be built side by
  # side. Packages we regenerate replace upstream's and still get its fixups.
  (rosLib.rosDistroOverlay {
    distro = "banana";
    base = "jazzy";
    packages = ./distros/banana;
  })

  # mango: a distro of its own, generated from rosdistro/ (a snapshot of
  # rolling) with nothing underneath it. It still takes rolling's fixups,
  # which carry the vendored source hashes for these versions.
  (rosLib.rosDistroOverlay {
    distro = "mango";
    overridesFrom = "rolling";
    packages = ./distros/mango;
  })

  # Until lopsided98/nix-ros-overlay#963 lands, rolling's tinyxml-2 fixup
  # checks its version against behaviortree-cpp, which mango doesn't have.
  (final: prev: {
    rosPackages = prev.rosPackages // {
      mango = prev.rosPackages.mango.overrideScope (rosSelf: rosSuper: {
        tinyxml-2 = rosSuper.tinyxml-2.overrideAttrs { preConfigure = ""; };
      });
    };
  })
] final prev

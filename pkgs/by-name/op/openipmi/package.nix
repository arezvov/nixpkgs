{
  stdenv,
  buildPackages,
  fetchurl,
  popt,
  ncurses,
  python3,
  readline,
  lib,
  nixosTests,
  openssl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "OpenIPMI";
  version = "2.0.38";

  src = fetchurl {
    url = "mirror://sourceforge/openipmi/OpenIPMI-${finalAttrs.version}.tar.gz";
    hash = "sha256-YUCXRENAUZ7urLHV0FIQOx5t01PhFB19pSTgkGhEL1o=";
  };

  postConfigure = lib.optionalString (!stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    substituteInPlace lanserv/Makefile \
      --replace-fail "sdrcomp/sdrcomp_build -o" "${buildPackages.openipmi}/bin/sdrcomp -o"
  '';

  strictDeps = true;

  nativeBuildInputs = [
    python3
  ];

  buildInputs = [
    ncurses
    popt
    python3
    readline
    openssl
  ];

  makeFlags = [
    "BUILD_CC=${stdenv.cc.targetPrefix}cc"
  ];

  # Include SDR files; ipmi-sim requires .bsdr (installed as sdr.20.main) to
  # advertise its sensor names.
  postInstall = ''
    install -Dm444 lanserv/ipmisim1.sdrs $out/share/openipmi/ipmisim1.sdrs
    install -Dm444 lanserv/ipmisim1.bsdr $out/share/openipmi/ipmisim1.bsdr
  '';

  outputs = [
    "out"
    "lib"
    "dev"
    "man"
  ];

  passthru.tests = { inherit (nixosTests.prometheus-exporters) ipmi; };

  meta = {
    homepage = "https://openipmi.sourceforge.io/";
    description = "User-level library that provides a higher-level abstraction of IPMI and generic services";
    license = with lib.licenses; [
      gpl2Only
      lgpl2Only
    ];
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ arezvov ];
  };
})

{
	pkgs,
	lib,
	stdenv,
	meson,
	ninja,
	mbedtls,

	ps3netsrv-src,
	ps3netsrv-ver,
}:
stdenv.mkDerivation (finalAttrs: {
	pname = "ps3netsrv";
	version = ps3netsrv-ver;
	meta = {
		maintainers = [{
			name = "LAK132";
			github = "LAK132";
			githubId = 1386467;
		}];
		platforms =
			lib.platforms.linux ++
			lib.platforms.darwin ++
			lib.platforms.windows;
		mainProgram = "ps3netsrv";
	};

	src = ps3netsrv-src;

	nativeBuildInputs = [
		meson
		ninja
		mbedtls
	];

	buildInputs = [
		mbedtls
	];

	hardeningEnable = [
		"format"
	];
	hardeningDisable = [
		"fortify"
	];
})

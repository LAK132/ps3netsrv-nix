# ps3netsrv-nix

## package

`ps3netsrv.packages.${system}.ps3netsrv`

```
nix build github:LAK132/ps3netsrv-nix
```

## app

`ps3netsrv.apps.${system}.ps3netsrv`

```
nix run github:LAK132/ps3netsrv-nix
```

## module

```nix
inputs.ps3netsrv.url = "github:LAK132/ps3netsrv-nix";
```

```nix
services.ps3netsrv = {
	enable        = true;
	rootdirectory = "/mnt/media/ps3";
	port          = 38008;       # optional
	whitelist     = "192.168.1.*";
	openFirewall  = true;        # optional
	user          = "ps3netsrv"; # optional
	group         = "ps3netsrv"; # optional
};
```

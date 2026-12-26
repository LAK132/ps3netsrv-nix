# ps3netsrv-nix

https://github.com/aldostools/ps3netsrv

## package

`ps3netsrv.packages.${system}.ps3netsrv`:

```
nix build github:LAK132/ps3netsrv-nix#ps3netsrv
```

`ps3netsrv.packages.${system}.ps3mkiso`:


```
nix build github:LAK132/ps3netsrv-nix#ps3mkiso
```

## app

`ps3netsrv.apps.${system}.ps3netsrv`:

```
nix run github:LAK132/ps3netsrv-nix#ps3netsrv
```

`ps3netsrv.apps.${system}.ps3mkiso`:

```
nix run github:LAK132/ps3netsrv-nix#ps3mkiso
```

## module

```nix
inputs.ps3netsrv.url = "github:LAK132/ps3netsrv-nix";
```

```nix
users.users.${user}.packages = with pkgs; [
	ps3netsrv
	ps3mkiso
];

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

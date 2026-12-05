function nrs --description 'Rebuild NixOS with nix-output-monitor'
    sudo nixos-rebuild switch --log-format internal-json -v $argv &| nom --json
end

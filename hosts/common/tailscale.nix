{ config, ... }:

{
  services.tailscale.enable = true;

  # Let traffic over the tailnet bypass the firewall rules below (ssh, etc),
  # without opening those ports to the physical LAN or internet.
  networking.firewall.trustedInterfaces = [ "tailscale0" ];
  # Tailscale's own coordination traffic still needs to get out/in.
  networking.firewall.allowedUDPPorts = [ config.services.tailscale.port ];
}

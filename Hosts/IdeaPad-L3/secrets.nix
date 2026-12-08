let
  host              = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMeWxaC786AC8rHvNHCXvoE579imZHcobEvJqQpyR6Bx root@IdeaPad-L3";
  eggs-key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILWulMvOSq4thV/tQ0jEyUmxA0X/yhgMUd1WsI9FzUL+ hacktheegg-AGENIX";
in
{
  "./Secrets/Tunnel-Token.age".publicKeys = [ host eggs-key ];
  "./Secrets/restic-htpass.age".publicKeys = [ host eggs-key ];
}

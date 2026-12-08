let
  host              = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFXh6RiiBaXYWLo69xZS7c9d3DriJI4dVaj/fVlfNWJi nixos host key";
  eggs-key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG3G3MXV0lULAAMHHR5vj8rOD+9mc/jAuvbbKOQ/jTrH agenix recovery";
in
{
  "./Secrets/ntfy-creds.age".publicKeys = [ host eggs-key ];
  "./Secrets/ntfy-url.age".publicKeys   = [ host eggs-key ];
}

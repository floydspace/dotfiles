host := "MacBookM2Pro"

default:
  @just --list

# Preview what a switch would change
dry:
  nh darwin switch . -H {{host}} --dry

# Apply the darwin configuration
switch:
  nh darwin switch . -H {{host}}

# Update flake inputs
update:
  nix flake update

# Remove old generations, keeping the last 5
clean:
  nh clean all --keep 5

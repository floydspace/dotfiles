default:
  @just --list

# Preview what a switch would change
dry:
  nh darwin switch --dry

# Apply the darwin configuration
switch:
  nh darwin switch

# Update flake inputs
update:
  nix flake update

# Remove old generations, keeping the last 5
clean:
  nh clean all --keep 5

#compdef packarch-update

local -a opts
opts=(
    {-c,--check}'[Check for available updates]'
    {-l,--list}'[Display the list of pending updates]'
    {-d,--devel}'[Include AUR development packages updates]'
    {-n,--news}'[Display latest Arch news]'
    {-s,--services}'[Check for services requiring a post upgrade restart]'
    {-m,--mirrors}'[Rank the mirrors by speed and update the mirrorlists]'
    {-D,--debug}'[Display debug traces]'
    --gen-config'[Generate a default / example configuration file]'
    --show-config'[Display the current configuration file]'
    --edit-config'[Edit the current configuration file]'
    --interval'[Display or set the interval between automated update checks]:interval:(10min 30min 1h 6h 1d)'
    --tray'[Launch the Packarch-Update systray applet]'
    {-h,--help}'[Display the help message]'
    {-V,--version}'[Display version information]'
)

_arguments $opts

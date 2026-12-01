complete -c packarch-update -f

complete -c packarch-update -s c -l check -d 'Check for available updates'
complete -c packarch-update -s l -l list -d 'Display the list of pending updates'
complete -c packarch-update -s d -l devel -d 'Include AUR development packages updates'
complete -c packarch-update -s n -l news -d 'Display latest Arch news'
complete -c packarch-update -s s -l services -d 'Check for services requiring a post upgrade restart'
complete -c packarch-update -s D -l debug -d 'Display debug traces'
complete -c packarch-update -l gen-config -d 'Generate a default / example configuration file'
complete -c packarch-update -l show-config -d 'Display the current configuration file'
complete -c packarch-update -l edit-config -d 'Edit the current configuration file'
complete -c packarch-update -l tray -d 'Launch the Packarch-Update systray applet'
complete -c packarch-update -s h -l help -d 'Display the help message'
complete -c packarch-update -s V -l version -d 'Display version information'

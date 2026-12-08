_packarch-update() {
	local arg="${2}"
	local -a opts
	opts=('-c --check
	       -l --list
	       -d --devel
	       -n --news
	       -s --services
	       -m --mirrors
	       -D --debug
	       --gen-config
	       --show-config
	       --edit-config
	       --interval
	       --tray
	       -h --help
	       -V --version')

	COMPREPLY=( $(compgen -W "${opts[*]}" -- "${arg}") )
}

complete -F _packarch-update packarch-update

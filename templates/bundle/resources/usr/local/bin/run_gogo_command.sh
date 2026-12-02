#!/bin/bash

source /usr/local/bin/_liferay_bundle_common.sh

function main {
	if [ -z "${1}" ]
	then
		print_help
	fi

	run_gogo_command "${*}"

	if [[ "${?}" -gt 0 ]]
	then
		echo "The Gogo shell did not respond, or \"${*}\" did not finish within 2 minutes." >&2

		exit 1
	fi
}

function print_help {
	echo "Usage: ${0} <command>"
	echo ""
	echo "The script runs a command in the Gogo shell, waits for it to finish, and prints its output."
	echo ""
	echo "Example: ${0} lb"

	exit 2
}

main "${@}"

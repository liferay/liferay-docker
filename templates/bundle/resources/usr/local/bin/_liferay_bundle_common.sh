#!/bin/bash

function execute_scripts {
	if [ -e "${1}" ] && [ -n "$(find "${1}" -maxdepth 1 -name "*.sh" -printf "%f\n")" ]
	then
		echo "[LIFERAY] Executing scripts in ${1}:"

		for SCRIPT_NAME in $(find "${1}" -maxdepth 1 -name "*.sh" -printf "%f\n" | sort)
		do
			echo ""
			echo "[LIFERAY] Executing ${SCRIPT_NAME}."

			source "${1}/${SCRIPT_NAME}"
		done

		echo ""
	fi
}

function run_gogo_command {
	coproc GOGO {
		telnet 127.0.0.1 11311 2> /dev/null
	}

	local exit_code=1
	local gogo_pid=${GOGO_PID}
	local output

	if _read_gogo_output 30 > /dev/null
	then
		echo "${1}" >& "${GOGO[1]}"

		output=$(_read_gogo_output "${2:-120}")

		exit_code=${?}
	fi

	kill "${gogo_pid}" 2> /dev/null

	wait "${gogo_pid}" 2> /dev/null

	if [[ "${exit_code}" -gt 0 ]]
	then
		return 1
	fi

	echo "${output}" | \
		tr --delete "\r" | \
		tail --lines=+2 | \
		sed --expression "/^\s*$/d"
}

function update_container_status {
	if [ "${LIFERAY_CONTAINER_STATUS_ENABLED}" != "true" ]
	then
		return
	fi

	local old_status=$(grep status= /opt/liferay/container_status)

	old_status=$(echo "${old_status}" | sed --expression "s/^status=//")

	if [ "${old_status}" == "${1}" ]
	then
		touch /opt/liferay/container_status

		return
	fi

	echo "Container status: ${1}"

	(
		echo "status=${1}"
		echo "update_time=$(date +%s)"
	) > /opt/liferay/container_status
}

function _read_gogo_output {
	local buffer=""
	local chunk
	local deadline=$((SECONDS + ${1}))
	local exit_code

	while [[ "${buffer}" != *"g! " ]]
	do
		if [[ "${SECONDS}" -ge "${deadline}" ]]
		then
			return 1
		fi

		chunk=""

		IFS= read \
			-N 65536 \
			-d "" \
			-r \
			-t 0.2 \
			chunk 2> /dev/null <& "${GOGO[0]}"

		exit_code=${?}

		buffer+="${chunk}"

		if [[ "${exit_code}" -gt 0 ]] && [[ "${exit_code}" -le 128 ]] && [ -z "${chunk}" ]
		then
			return 1
		fi
	done

	echo "${buffer}" | sed --expression "s/g! $//"
}
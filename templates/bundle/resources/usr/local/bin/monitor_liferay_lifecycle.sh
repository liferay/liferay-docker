#!/bin/bash

source /usr/local/bin/_liferay_bundle_common.sh

function generate_thread_dump {
	mkdir --parents "${LIFERAY_CONTAINER_THREAD_DUMPS_DIRECTORY}"

	local file_name="${LIFERAY_CONTAINER_THREAD_DUMPS_DIRECTORY}/$(hostname)_$(date +'%Y-%m-%d_%H-%M-%S').tdump"

	jattach "$(cat "${LIFERAY_PID}")" threaddump | \
		tee "${file_name}" | \
		gzip | \
		base64 --wrap 102400 - | \
		awk '{print "Line #" NR " of b64(gzip(thread dump)): " $0}' > /proc/1/fd/1

	lecho "Generated a thread dump at ${file_name}."
}

function kill_service {
	lecho "Killing container since it reached the LIFERAY_CONTAINER_KILL_ON_FAILURE threshold."

	kill "$(cat "${LIFERAY_PID}")"

	lecho "Waiting 30 seconds for shut down."

	sleep 30

	lecho "Forcefully killing the Liferay service in the container."

	kill -9 "$(cat "${LIFERAY_PID}")"
}

function lecho {
	echo -en "Lifecycle monitor: "

	echo "${@}"
}

function main {
	local curl_max_time=$((LIFERAY_CONTAINER_STATUS_REQUEST_TIMEOUT + 10))
	local fail_count=0
	local modules_active=false
	local started=false

	update_container_status liferay-start

	if [ -z "${LIFERAY_CONTAINER_STATUS_ACTIVE_MODULES}" ]
	then
		modules_active=true
	fi

	while true
	do
		if [ "${started}" != "true" ]
		then
			touch_startup_lock
		fi

		local curl_content=""
		local thread_state_exit_code=""

		curl_content=$( \
			curl \
				--connect-timeout "${LIFERAY_CONTAINER_STATUS_REQUEST_TIMEOUT}" \
				--connect-to ":80:localhost:8080" \
				--fail \
				--max-time "${curl_max_time}" \
				--show-error \
				--silent \
				"${LIFERAY_CONTAINER_STATUS_REQUEST_URL}" 2> /dev/null)

		local exit_code=${?}

		if [[ "${exit_code}" -gt 0 ]]
		then
			if [ "${started}" == "true" ]
			then
				if [ "${LIFERAY_CONTAINER_TOMCAT_THREAD_ACTIVE_COUNT_ENABLED}" == "true" ] && [ -n "${LIFERAY_CONTAINER_TOMCAT_THREAD_ACTIVE_COUNT_THRESHOLD}" ]
				then
					local tomcat_thread_active_count=$( \
						curl \
							--max-time "${LIFERAY_CONTAINER_PROMETHEUS_CURL_MAX_TIME}" \
							--silent \
							"http://localhost:15000/metrics" | \
							grep "^catalina_executor_activecount" | \
							cut --delimiter=' ' --fields=2 | \
							cut --delimiter='.' --fields=1)

					lecho "The Tomcat thread active count is ${tomcat_thread_active_count}."

					if [[ "${tomcat_thread_active_count}" =~ ^[0-9]+$ ]] && [[ "${tomcat_thread_active_count}" -ge "${LIFERAY_CONTAINER_TOMCAT_THREAD_ACTIVE_COUNT_THRESHOLD}" ]]
					then
						lecho "Checking the JVM thread state of the Liferay service."

						(/usr/local/bin/get_thread_state.sh)

						thread_state_exit_code=${?}

						if [[ "${thread_state_exit_code}" -gt 1 ]]
						then
							generate_thread_dump

							update_container_status "fail,http-response-error,curl-return-code-${exit_code},threads-are-same"
						fi
					fi
				else
					generate_thread_dump

					update_container_status "fail,http-response-error,curl-return-code-${exit_code}"
				fi
			fi
		elif [ -n "${LIFERAY_CONTAINER_STATUS_REQUEST_CONTENT}" ]
		then
			curl_content=$(echo "${curl_content}" | grep "${LIFERAY_CONTAINER_STATUS_REQUEST_CONTENT}")

			exit_code=${?}

			if [[ "${exit_code}" -gt 0 ]] && [ "${started}" == "true" ]
			then
				generate_thread_dump

				update_container_status fail,content-missing
			fi
		fi

		if [[ "${exit_code}" -eq 0 || ( -n "${thread_state_exit_code}" && "${thread_state_exit_code}" -lt 2 ) ]]
		then
			fail_count=0

			started=true

			if [ "${modules_active}" == "true" ]
			then
				update_container_status live
			else
				update_container_status waiting-for-modules-to-become-active
			fi
		fi

		if [ "${modules_active}" == "false" ] && [ "${started}" == "true" ]
		then
			local telnet_content=$(run_gogo_command ss)

			local active_count=$( \
				echo "${telnet_content}" | \
					grep --extended-regexp "${LIFERAY_CONTAINER_STATUS_ACTIVE_MODULES}" | \
					grep --count ACTIVE)

			local module_count=$( \
				echo "${telnet_content}" | \
					grep \
						--count \
						--extended-regexp \
						"${LIFERAY_CONTAINER_STATUS_ACTIVE_MODULES}")

			if [ -z "${telnet_content}" ]
			then
				lecho "Unable to list the modules in the Gogo shell."
			elif [[ "${module_count}" -eq 0 ]]
			then
				lecho "No modules are available that match: ${LIFERAY_CONTAINER_STATUS_ACTIVE_MODULES}"
			elif [[ "${module_count}" -eq "${active_count}" ]]
			then
				update_container_status live

				modules_active=true
			else
				lecho "Modules pending activation:"

				echo "${telnet_content}" | \
					grep --extended-regexp "${LIFERAY_CONTAINER_STATUS_ACTIVE_MODULES}" | \
					grep --invert-match ACTIVE
			fi
		fi

		if [[ "${LIFERAY_CONTAINER_KILL_ON_FAILURE}" -gt 0 ]] && [[ "${exit_code}" -gt 0 ]] && [ "${started}" == "true" ]
		then
			fail_count=$((fail_count + 1))

			if [[ "${fail_count}" -eq "${LIFERAY_CONTAINER_KILL_ON_FAILURE}" ]]
			then
				kill_service
			fi
		fi

		if [ "${modules_active}" != "true" ] || [ "${started}" != "true" ]
		then
			sleep 3
		else
			sleep 30
		fi
	done
}

function remove_startup_lock {
	if [ -n "${LIFERAY_CONTAINER_STARTUP_LOCK_FILE}" ] && [ -e "${LIFERAY_CONTAINER_STARTUP_LOCK_FILE}" ]
	then
		rm --force --recursive "${LIFERAY_CONTAINER_STARTUP_LOCK_FILE}"
	fi
}

function touch_startup_lock {
	if [ -n "${LIFERAY_CONTAINER_STARTUP_LOCK_FILE}" ] && [ -e "${LIFERAY_CONTAINER_STARTUP_LOCK_FILE}" ]
	then
		touch "${LIFERAY_CONTAINER_STARTUP_LOCK_FILE}"
	fi
}

main
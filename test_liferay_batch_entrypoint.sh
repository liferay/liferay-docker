#!/bin/bash

source ./_test_common.sh

function main {
	test_liferay_batch_entrypoint_authenticates_with_client_secret_over_private_key
	test_liferay_batch_entrypoint_authenticates_with_private_key_jwt
	test_liferay_batch_entrypoint_encodes_query_parameter_keys
	test_liferay_batch_entrypoint_forwards_configuration
	test_liferay_batch_entrypoint_import_task_status
	test_liferay_batch_entrypoint_logs_ignored_configuration
	test_liferay_batch_entrypoint_logs_large_payload_as_one_record
	test_liferay_batch_entrypoint_logs_structured_json
	test_liferay_batch_entrypoint_omits_server_side_configuration
	test_liferay_batch_entrypoint_polls_with_backoff
	test_liferay_batch_entrypoint_removes_the_items_file
	test_liferay_batch_entrypoint_reports_completed_with_failed_items
	test_liferay_batch_entrypoint_reports_poll_http_error
	test_liferay_batch_entrypoint_reports_post_error_body
	test_liferay_batch_entrypoint_reports_unparseable_poll_response
	test_liferay_batch_entrypoint_requires_oauth_app_erc
	test_liferay_batch_entrypoint_requires_private_key_jwt_client_id
	test_liferay_batch_entrypoint_requires_rsa_private_key
	test_liferay_batch_entrypoint_retries_transient_poll_failure
}

function set_up {
	common_set_up

	_TEST_FIXTURE_DIR=$(mktemp --directory)

	mkdir --parents "${_TEST_FIXTURE_DIR}/batch" "${_TEST_FIXTURE_DIR}/bin" "${_TEST_FIXTURE_DIR}/tmp" "${_TEST_FIXTURE_DIR}/lxc/dxp-metadata" "${_TEST_FIXTURE_DIR}/lxc/ext-init-metadata"

	echo "localhost" > "${_TEST_FIXTURE_DIR}/lxc/dxp-metadata/com.liferay.lxc.dxp.main.domain"
	echo "http" > "${_TEST_FIXTURE_DIR}/lxc/dxp-metadata/com.liferay.lxc.dxp.server.protocol"
	echo "id" > "${_TEST_FIXTURE_DIR}/lxc/ext-init-metadata/test.oauth2.headless.server.client.id"
	echo "secret" > "${_TEST_FIXTURE_DIR}/lxc/ext-init-metadata/test.oauth2.headless.server.client.secret"
	echo "/o/oauth2/token" > "${_TEST_FIXTURE_DIR}/lxc/ext-init-metadata/test.oauth2.token.uri"

	echo "{\"configuration\": {\"className\": \"Foo\", \"parameters\": {\"createStrategy\": \"UPSERT\"}}, \"items\": [{\"name\": \"x\"}]}" > "${_TEST_FIXTURE_DIR}/batch/00-test.batch-engine-data.json"

	touch "${_TEST_FIXTURE_DIR}/poll_count"
	touch "${_TEST_FIXTURE_DIR}/post_url"
	touch "${_TEST_FIXTURE_DIR}/token_request"

	_write_curl_stub

	export _TEST_POLL_BODY="{\"executeStatus\": \"COMPLETED\", \"failedItems\": []}"
	export _TEST_POLL_COUNT_FILE="${_TEST_FIXTURE_DIR}/poll_count"
	export _TEST_POLL_HTTP_STATUS="200"
	export _TEST_POLL_TRANSIENT_BODY=""
	export _TEST_POLL_TRANSIENT_COUNT="0"
	export _TEST_POST_BODY="{\"externalReferenceCode\": \"ERC-1\"}"
	export _TEST_POST_HTTP_STATUS="200"
	export _TEST_POST_URL_FILE="${_TEST_FIXTURE_DIR}/post_url"
	export _TEST_TOKEN_BODY="{\"access_token\": \"token\", \"expires_in\": 600}"
	export _TEST_TOKEN_HTTP_STATUS="200"
	export _TEST_TOKEN_REQUEST_FILE="${_TEST_FIXTURE_DIR}/token_request"
}

function tear_down {
	common_tear_down

	rm --force --recursive "${_TEST_FIXTURE_DIR}"

	unset _TEST_ENTRYPOINT_EXIT_CODE
	unset _TEST_ENTRYPOINT_OUTPUT
	unset _TEST_FIXTURE_DIR
	unset _TEST_POLL_BODY
	unset _TEST_POLL_COUNT_FILE
	unset _TEST_POLL_HTTP_STATUS
	unset _TEST_POLL_TRANSIENT_BODY
	unset _TEST_POLL_TRANSIENT_COUNT
	unset _TEST_POST_BODY
	unset _TEST_POST_HTTP_STATUS
	unset _TEST_POST_URL_FILE
	unset _TEST_TOKEN_BODY
	unset _TEST_TOKEN_HTTP_STATUS
	unset _TEST_TOKEN_REQUEST_FILE
}

function test_liferay_batch_entrypoint_authenticates_with_client_secret_over_private_key {
	set_up

	_write_private_key "2048"

	_TEST_ENTRYPOINT_OUTPUT=$(LIFERAY_BATCH_OAUTH2_PRIVATE_KEY_DIR="${_TEST_FIXTURE_DIR}/oauth2-private-key" _run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals \
		"$(_output_contains "Authenticating with private_key_jwt.")" "false" \
		"$(_token_request_contains "client_assertion=")" "false" \
		"$(_token_request_contains "client_id=id&")" "true" \
		"$(_token_request_contains "client_secret=secret")" "true" \
		"${_TEST_ENTRYPOINT_EXIT_CODE}" "0"

	tear_down
}

function test_liferay_batch_entrypoint_authenticates_with_private_key_jwt {
	_test_liferay_batch_entrypoint_authenticates_with_private_key_jwt "id" "true" "2044"
	_test_liferay_batch_entrypoint_authenticates_with_private_key_jwt "id" "true" "2048"
	_test_liferay_batch_entrypoint_authenticates_with_private_key_jwt "id-private-key-jwt" "false" "2048"
}

function test_liferay_batch_entrypoint_encodes_query_parameter_keys {
	_test_liferay_batch_entrypoint_forwards_configuration "{\"className\": \"Foo\", \"parameters\": {\"a&b\": \"v\"}}" "a%26b=v" "true"
}

function test_liferay_batch_entrypoint_forwards_configuration {
	_test_liferay_batch_entrypoint_forwards_configuration "{\"className\": \"Foo\", \"taskItemDelegateName\": \"C_Bar\"}" "taskItemDelegateName=C_Bar" "true"
	_test_liferay_batch_entrypoint_forwards_configuration "{\"callbackURL\": \"http://example.com/done\", \"className\": \"Foo\"}" "callbackURL=http%3A%2F%2Fexample.com%2Fdone" "true"
	_test_liferay_batch_entrypoint_forwards_configuration "{\"className\": \"Foo\", \"fieldNameMappingMap\": {\"a\": \"b\", \"c\": \"d\"}}" "fieldNameMapping=a%3Db%2Cc%3Dd" "true"

	_test_liferay_batch_entrypoint_forwards_configuration "{\"className\": \"Foo\", \"parameters\": {\"taskItemDelegateName\": \"C_FromParameters\"}, \"taskItemDelegateName\": \"C_Sibling\"}" "taskItemDelegateName=C_Sibling" "true"
	_test_liferay_batch_entrypoint_forwards_configuration "{\"className\": \"Foo\", \"parameters\": {\"taskItemDelegateName\": \"C_FromParameters\"}, \"taskItemDelegateName\": \"C_Sibling\"}" "C_FromParameters" "false"
}

function test_liferay_batch_entrypoint_import_task_status {
	_test_liferay_batch_entrypoint_import_task_status "{\"executeStatus\": \"COMPLETED\", \"failedItems\": []}" "0"
	_test_liferay_batch_entrypoint_import_task_status "{\"executeStatus\": \"FAILED\"}" "1"
}

function test_liferay_batch_entrypoint_logs_ignored_configuration {
	set_up

	echo "{\"configuration\": {\"className\": \"Foo\", \"onErrorFail\": \"false\"}, \"items\": [{\"name\": \"x\"}]}" > "${_TEST_FIXTURE_DIR}/batch/00-test.batch-engine-data.json"

	_TEST_ENTRYPOINT_OUTPUT=$(_run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals \
		"$(_output_contains "Ignoring batch configuration: onErrorFail")" "true" \
		"${_TEST_ENTRYPOINT_EXIT_CODE}" "0"

	tear_down

	set_up

	echo "{\"configuration\": {\"callbackURL\": \"http://x/y\", \"className\": \"Foo\", \"fieldNameMappingMap\": {\"a\": \"b\"}, \"parameters\": {}, \"taskItemDelegateName\": \"C_Bar\"}, \"items\": [{\"name\": \"x\"}]}" > "${_TEST_FIXTURE_DIR}/batch/00-test.batch-engine-data.json"

	_TEST_ENTRYPOINT_OUTPUT=$(_run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals \
		"$(_output_contains "Ignoring batch configuration")" "false" \
		"${_TEST_ENTRYPOINT_EXIT_CODE}" "0"

	tear_down
}

function test_liferay_batch_entrypoint_logs_large_payload_as_one_record {
	set_up

	jq --compact-output --null-input '{"configuration": {"className": "Foo"}, "items": [range(4000) | {"description": "0123456789012345678901234567890123456789", "externalReferenceCode": "ERC-\(.)", "name": "Item \(.)"}]}' > "${_TEST_FIXTURE_DIR}/batch/00-test.batch-engine-data.json"

	_TEST_ENTRYPOINT_OUTPUT=$(LIFERAY_BATCH_STRUCTURED_LOGGING_ENABLED=true _run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals \
		"$(_output_json_values "select(.message | startswith(\"Items: \")) | .message | length > 131072")" "true" \
		"$(_output_json_values ".script")" "liferay_batch_entrypoint.sh" \
		"${_TEST_ENTRYPOINT_EXIT_CODE}" "0"

	tear_down
}

function test_liferay_batch_entrypoint_logs_structured_json {
	set_up

	export _TEST_POLL_BODY="{\"executeStatus\": \"FAILED\"}"

	_TEST_ENTRYPOINT_OUTPUT=$(LIFERAY_BATCH_STRUCTURED_LOGGING_ENABLED=true _run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals \
		"$(_output_json_values ".script")" "liferay_batch_entrypoint.sh" \
		"$(_output_json_values ".severity")" "ERROR INFO" \
		"${_TEST_ENTRYPOINT_EXIT_CODE}" "1"

	tear_down
}

function test_liferay_batch_entrypoint_omits_server_side_configuration {
	_test_liferay_batch_entrypoint_forwards_configuration "{\"className\": \"Foo\", \"companyId\": 123}" "companyId" "false"
	_test_liferay_batch_entrypoint_forwards_configuration "{\"className\": \"Foo\", \"multiCompany\": true}" "multiCompany" "false"
	_test_liferay_batch_entrypoint_forwards_configuration "{\"className\": \"Foo\", \"userId\": 456}" "userId" "false"
	_test_liferay_batch_entrypoint_forwards_configuration "{\"className\": \"Foo\", \"version\": \"1.0\"}" "version" "false"
}

function test_liferay_batch_entrypoint_polls_with_backoff {
	set_up

	export _TEST_POLL_BODY="{\"executeStatus\": \"STARTED\"}"

	_TEST_ENTRYPOINT_OUTPUT=$(LIFERAY_BATCH_MAX_WAIT_SECONDS=3 _run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals \
		"$(wc --lines < "${_TEST_FIXTURE_DIR}/poll_count")" "3" \
		"$(_output_contains "did not reach a terminal state")" "true" \
		"${_TEST_ENTRYPOINT_EXIT_CODE}" "1"

	tear_down
}

function test_liferay_batch_entrypoint_removes_the_items_file {
	set_up

	_TEST_ENTRYPOINT_OUTPUT=$(_run_entrypoint)

	local completed_file_count=$(ls "${_TEST_FIXTURE_DIR}/tmp" | wc --lines)

	export _TEST_POST_HTTP_STATUS="400"

	_TEST_ENTRYPOINT_OUTPUT=$(_run_entrypoint)

	assert_equals \
		"${completed_file_count}" "0" \
		"$(ls "${_TEST_FIXTURE_DIR}/tmp" | wc --lines)" "0"

	tear_down
}

function test_liferay_batch_entrypoint_reports_completed_with_failed_items {
	set_up

	export _TEST_POLL_BODY="{\"executeStatus\": \"COMPLETED\", \"failedItems\": [{\"itemIndex\": 3, \"message\": \"Unable to convert the item\"}]}"

	_TEST_ENTRYPOINT_OUTPUT=$(_run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals \
		"$(_output_contains "completed with 1 failed item(s)")" "true" \
		"$(_output_contains "Item 3: Unable to convert the item")" "true" \
		"${_TEST_ENTRYPOINT_EXIT_CODE}" "1"

	tear_down
}

function test_liferay_batch_entrypoint_reports_poll_http_error {
	set_up

	export _TEST_POLL_BODY="{\"status\": \"NOT_FOUND\", \"title\": \"No ImportTask exists with the external reference code.\"}"
	export _TEST_POLL_HTTP_STATUS="404"

	_TEST_ENTRYPOINT_OUTPUT=$(LIFERAY_BATCH_MAX_WAIT_SECONDS=3 _run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals \
		"$(wc --lines < "${_TEST_FIXTURE_DIR}/poll_count")" "1" \
		"$(_output_contains "errored with HTTP status 404")" "true" \
		"$(_output_contains "No ImportTask exists with the external reference code.")" "true" \
		"${_TEST_ENTRYPOINT_EXIT_CODE}" "1"

	tear_down
}

function test_liferay_batch_entrypoint_reports_post_error_body {
	set_up

	export _TEST_POST_BODY="{\"status\": \"BAD_REQUEST\", \"title\": \"This external reference code is already in use.\"}"
	export _TEST_POST_HTTP_STATUS="400"

	_TEST_ENTRYPOINT_OUTPUT=$(_run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals \
		"$(_output_contains "already in use")" "true" \
		"$(_output_contains "HTTP status 400")" "true" \
		"${_TEST_ENTRYPOINT_EXIT_CODE}" "1"

	tear_down
}

function test_liferay_batch_entrypoint_reports_unparseable_poll_response {
	set_up

	export _TEST_POLL_BODY="<html><body>502 Bad Gateway</body></html>"

	_TEST_ENTRYPOINT_OUTPUT=$(_run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals \
		"$(wc --lines < "${_TEST_FIXTURE_DIR}/poll_count")" "1" \
		"$(_output_contains "Unable to read a status")" "true" \
		"${_TEST_ENTRYPOINT_EXIT_CODE}" "1"

	tear_down
}

function test_liferay_batch_entrypoint_requires_oauth_app_erc {
	set_up

	_TEST_ENTRYPOINT_OUTPUT=$(LIFERAY_BATCH_OAUTH_APP_ERC="" _run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals \
		"$(_output_contains "Set the environment variable LIFERAY_BATCH_OAUTH_APP_ERC.")" "true" \
		"${_TEST_ENTRYPOINT_EXIT_CODE}" "1"

	tear_down
}

function test_liferay_batch_entrypoint_requires_private_key_jwt_client_id {
	set_up

	_write_private_key "2048"

	rm --force "${_TEST_FIXTURE_DIR}/lxc/ext-init-metadata/test.oauth2.headless.server.client.id"
	rm --force "${_TEST_FIXTURE_DIR}/lxc/ext-init-metadata/test.oauth2.headless.server.client.secret"
	rm --force "${_TEST_FIXTURE_DIR}/oauth2-private-key/test.oauth2.headless.server.client.id"

	_TEST_ENTRYPOINT_OUTPUT=$(LIFERAY_BATCH_OAUTH2_PRIVATE_KEY_DIR="${_TEST_FIXTURE_DIR}/oauth2-private-key" _run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals \
		"$(_output_contains "Unable to find the OAuth 2 client ID for test.")" "true" \
		"$(wc --bytes < "${_TEST_FIXTURE_DIR}/token_request")" "0" \
		"${_TEST_ENTRYPOINT_EXIT_CODE}" "1"

	tear_down
}

function test_liferay_batch_entrypoint_requires_rsa_private_key {
	set_up

	mkdir --parents "${_TEST_FIXTURE_DIR}/oauth2-private-key"

	openssl genpkey \
		-algorithm EC \
		-out "${_TEST_FIXTURE_DIR}/oauth2-private-key/private.key" \
		-pkeyopt ec_paramgen_curve:P-256 2> /dev/null

	rm --force "${_TEST_FIXTURE_DIR}/lxc/ext-init-metadata/test.oauth2.headless.server.client.secret"

	_TEST_ENTRYPOINT_OUTPUT=$(LIFERAY_BATCH_OAUTH2_PRIVATE_KEY_DIR="${_TEST_FIXTURE_DIR}/oauth2-private-key" _run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals \
		"$(_output_contains "The private key must be an unencrypted RSA key with the public exponent 65537.")" "true" \
		"$(wc --bytes < "${_TEST_FIXTURE_DIR}/token_request")" "0" \
		"${_TEST_ENTRYPOINT_EXIT_CODE}" "1"

	tear_down
}

function test_liferay_batch_entrypoint_retries_transient_poll_failure {
	set_up

	export _TEST_POLL_TRANSIENT_BODY="<html><body>503 Service Unavailable</body></html>"
	export _TEST_POLL_TRANSIENT_COUNT="2"

	_TEST_ENTRYPOINT_OUTPUT=$(_run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals \
		"$(wc --lines < "${_TEST_FIXTURE_DIR}/poll_count")" "3" \
		"$(_output_contains "errored with HTTP status 503")" "true" \
		"$(_output_contains "Retrying.")" "true" \
		"${_TEST_ENTRYPOINT_EXIT_CODE}" "0"

	tear_down
}

function _decode_base64url {
	local value=$(tr -- "-_" "+/")

	while [[ "$((${#value} % 4))" -ne 0 ]]
	do
		value="${value}="
	done

	base64 --decode <<< "${value}"
}

function _get_client_assertion_part {
	grep --only-matching "client_assertion=[^&]*" "${_TEST_FIXTURE_DIR}/token_request" | \
		cut --delimiter "=" --fields 2 | \
		cut --delimiter "." --fields "${1}" | \
		_decode_base64url
}

function _get_kid {
	local modulus=$( \
		openssl rsa \
			-in "${_TEST_FIXTURE_DIR}/oauth2-private-key/private.key" \
			-modulus \
			-noout | \
		sed --expression "s/^Modulus=//")

	if [[ "$((${#modulus} % 2))" -eq 1 ]]
	then
		modulus="0${modulus}"
	fi

	local modulus_base64url=$( \
		printf "%b" "$(sed --expression "s/../\\\\x&/g" <<< "${modulus}")" | \
		base64 --wrap 0 | \
		tr "+/" "-_" | \
		tr --delete "=")

	printf "{\"e\":\"AQAB\",\"kty\":\"RSA\",\"n\":\"%s\"}" "${modulus_base64url}" | \
		openssl dgst -binary -sha256 | \
		base64 --wrap 0 | \
		tr "+/" "-_" | \
		tr --delete "="
}

function _output_contains {
	if [[ "${_TEST_ENTRYPOINT_OUTPUT}" == *"${1}"* ]]
	then
		echo "true"

		return 0
	fi

	echo "false"

	return 1
}

function _output_json_values {
	jq --raw-output "${1}" <<< "${_TEST_ENTRYPOINT_OUTPUT}" | \
		sort --unique | \
		xargs
}

function _post_url_contains {
	if [[ "$(cat "${_TEST_FIXTURE_DIR}/post_url")" == *"${1}"* ]]
	then
		echo "true"

		return 0
	fi

	echo "false"

	return 1
}

function _run_entrypoint {
	PATH="${_TEST_FIXTURE_DIR}/bin:${PATH}" \
	TMPDIR="${_TEST_FIXTURE_DIR}/tmp" \
	LIFERAY_BATCH_DIR="${_TEST_FIXTURE_DIR}/batch" \
	LIFERAY_BATCH_OAUTH2_PRIVATE_KEY_DIR="${LIFERAY_BATCH_OAUTH2_PRIVATE_KEY_DIR-${_TEST_FIXTURE_DIR}/no-oauth2-private-key}" \
	LIFERAY_BATCH_OAUTH_APP_ERC="${LIFERAY_BATCH_OAUTH_APP_ERC-test}" \
	LIFERAY_BATCH_SITE_INITIALIZER_DIR="${_TEST_FIXTURE_DIR}/no-site-initializer" \
	LIFERAY_ROUTES_CLIENT_EXTENSION="${_TEST_FIXTURE_DIR}/lxc/ext-init-metadata" \
	LIFERAY_ROUTES_DXP="${_TEST_FIXTURE_DIR}/lxc/dxp-metadata" \
		bash ./templates/batch/resources/usr/local/bin/liferay_batch_entrypoint.sh 2>&1
}

function _test_liferay_batch_entrypoint_authenticates_with_private_key_jwt {
	set_up

	_write_private_key "${3}"

	rm --force "${_TEST_FIXTURE_DIR}/lxc/ext-init-metadata/test.oauth2.headless.server.client.secret"

	if [ "${2}" == "false" ]
	then
		rm --force "${_TEST_FIXTURE_DIR}/lxc/ext-init-metadata/test.oauth2.headless.server.client.id"
	fi

	_TEST_ENTRYPOINT_OUTPUT=$(LIFERAY_BATCH_OAUTH2_PRIVATE_KEY_DIR="${_TEST_FIXTURE_DIR}/oauth2-private-key" _run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals \
		"$(_output_contains "Authenticating with private_key_jwt.")" "true" \
		"$(_token_request_contains "client_assertion_type=urn%3Aietf%3Aparams%3Aoauth%3Aclient-assertion-type%3Ajwt-bearer")" "true" \
		"$(_token_request_contains "client_id=${1}&")" "true" \
		"$(_token_request_contains "client_secret=")" "false" \
		"$(_get_client_assertion_part 1 | jq --raw-output ".kid")" "$(_get_kid)" \
		"$(_get_client_assertion_part 2 | jq --raw-output "[.aud, .iss, .sub, .exp - .iat] | join(\" \")")" "http://localhost/o/oauth2/token ${1} ${1} 120" \
		"$(_verify_client_assertion_signature)" "Verified OK" \
		"${_TEST_ENTRYPOINT_EXIT_CODE}" "0"

	tear_down
}

function _test_liferay_batch_entrypoint_forwards_configuration {
	set_up

	echo "{\"configuration\": ${1}, \"items\": [{\"name\": \"x\"}]}" > "${_TEST_FIXTURE_DIR}/batch/00-test.batch-engine-data.json"

	_TEST_ENTRYPOINT_OUTPUT=$(_run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals \
		"$(_post_url_contains "${2}")" "${3}" \
		"${_TEST_ENTRYPOINT_EXIT_CODE}" "0"

	tear_down
}

function _test_liferay_batch_entrypoint_import_task_status {
	set_up

	export _TEST_POLL_BODY=${1}

	_TEST_ENTRYPOINT_OUTPUT=$(LIFERAY_BATCH_MAX_WAIT_SECONDS=3 _run_entrypoint)

	_TEST_ENTRYPOINT_EXIT_CODE=${?}

	assert_equals "${_TEST_ENTRYPOINT_EXIT_CODE}" "${2}"

	tear_down
}

function _token_request_contains {
	if [[ "$(cat "${_TEST_FIXTURE_DIR}/token_request")" == *"${1}"* ]]
	then
		echo "true"

		return 0
	fi

	echo "false"

	return 1
}

function _verify_client_assertion_signature {
	local client_assertion=$( \
		grep --only-matching "client_assertion=[^&]*" "${_TEST_FIXTURE_DIR}/token_request" | \
		cut --delimiter "=" --fields 2)

	openssl pkey \
		-in "${_TEST_FIXTURE_DIR}/oauth2-private-key/private.key" \
		-out "${_TEST_FIXTURE_DIR}/public.key" \
		-pubout

	cut \
		--delimiter "." \
		--fields 3 <<< "${client_assertion}" | \
		_decode_base64url > "${_TEST_FIXTURE_DIR}/signature"

	cut --delimiter "." --fields 1,2 <<< "${client_assertion}" | \
		tr --delete "\n" | \
		openssl dgst \
			-sha256 \
			-signature "${_TEST_FIXTURE_DIR}/signature" \
			-verify "${_TEST_FIXTURE_DIR}/public.key"
}

function _write_curl_stub {
	cat > "${_TEST_FIXTURE_DIR}/bin/curl" <<-STUB_EOF
		#!/bin/bash

		url="\${@: -1}"

		if [[ "\${url}" == */o/oauth2/token ]]
		then
			echo "\${@}" > "\${_TEST_TOKEN_REQUEST_FILE}"

			echo "\${_TEST_TOKEN_BODY}"
			echo "\${_TEST_TOKEN_HTTP_STATUS}"
		elif [[ "\${url}" == */by-external-reference-code/* ]]
		then
			echo "poll" >> "\${_TEST_POLL_COUNT_FILE}"

			if [[ "\$(wc --lines < "\${_TEST_POLL_COUNT_FILE}")" -le "\${_TEST_POLL_TRANSIENT_COUNT}" ]]
			then
				echo "\${_TEST_POLL_TRANSIENT_BODY}"
				echo "503"

				exit 0
			fi

			echo "\${_TEST_POLL_BODY}"
			echo "\${_TEST_POLL_HTTP_STATUS}"
		else
			echo "\${url}" > "\${_TEST_POST_URL_FILE}"

			echo "\${_TEST_POST_BODY}"
			echo "\${_TEST_POST_HTTP_STATUS}"
		fi
	STUB_EOF

	chmod +x "${_TEST_FIXTURE_DIR}/bin/curl"
}

function _write_private_key {
	mkdir --parents "${_TEST_FIXTURE_DIR}/oauth2-private-key"

	openssl genpkey \
		-algorithm RSA \
		-out "${_TEST_FIXTURE_DIR}/oauth2-private-key/private.key" \
		-pkeyopt "rsa_keygen_bits:${1}" 2> /dev/null

	echo "id-private-key-jwt" > "${_TEST_FIXTURE_DIR}/oauth2-private-key/test.oauth2.headless.server.client.id"
}

main
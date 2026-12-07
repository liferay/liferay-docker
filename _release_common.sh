#!/bin/bash

function download_product_version_list_html {
	local product_version_list_html=""

	if [ "${LIFERAY_RELEASE_TEST_MODE}" == "true" ]
	then
		product_version_list_html=$(cat "${_RELEASE_ROOT_DIR}/test-dependencies/actual/$(basename "${1}").html")
	elif [ "${1}" == "dxp/release-candidates" ]
	then
		product_version_list_html=$(gcloud storage ls "gs://liferay-releases-candidates/")
	else
		product_version_list_html=$(lc_curl "https://releases.liferay.com/${1}/")
	fi

	if [[ "${?}" -ne 0 ]]
	then
		return "${LIFERAY_COMMON_EXIT_CODE_BAD}"
	fi

	echo "${product_version_list_html}"
}

function get_due_date {
	local date=$(get_today)
	local number_of_working_days=${1}

	while [[ "${number_of_working_days}" -gt 0 ]]
	do
		date=$(date --date "${date} +1 day" +%Y-%m-%d)

		if [[ "$(date --date "${date}" +%u)" -le 5 ]]
		then
			number_of_working_days=$((number_of_working_days - 1))
		fi
	done

	echo "${date}"
}

function get_hotfix_dir_name {
	local product_version=$(_get_product_version "${1}")

	if is_cms_release "${product_version}"
	then
		echo "cms/${product_version}"
	else
		echo "${product_version}"
	fi
}

function get_latest_product_version {
	local product_group_version=${2}
	local product_name=""
	local product_version=${1}
	local product_version_regex="(?<=<a href=\"/"

	local quarterly_version_regex="\d{4}\.q[1-4]"

	if [ -n "${product_group_version}" ]
	then
		quarterly_version_regex=$(echo "${product_group_version}" | sed --expression "s/\./\\\\./g")
	fi

	if [ "${product_version}" == "dxp" ]
	then
		product_name="dxp"
		product_version_regex="${product_version_regex}${product_name}/)(7\.4\.13-u\d+)"
	elif [ "${product_version}" == "ga" ]
	then
		product_name="portal"
		product_version_regex="${product_version_regex}${product_name}/)(7\.4\.3\.\d+-ga\d+)"
	elif [ "${product_version}" == "lts" ]
	then
		product_name="dxp"
		product_version_regex="${product_version_regex}${product_name}/)(\d{4}\.q1\.[0-9]+-lts)"
	elif [ "${product_version}" == "quarterly" ]
	then
		product_name="dxp"
		product_version_regex="${product_version_regex}${product_name}/)(${quarterly_version_regex}\.\d+(-lts)?)(?=\")"
	elif [ "${product_version}" == "quarterly-candidate" ]
	then
		product_name="dxp/release-candidates"
		product_version_regex="${quarterly_version_regex}\.\d+(-lts)?(?=-\d+[/\"])"
	fi

	local product_version_list_html

	product_version_list_html=$(download_product_version_list_html "${product_name}")

	if [[ "${?}" -ne 0 ]]
	then
		lc_log ERROR "Unable to download the product version list."

		return "${LIFERAY_COMMON_EXIT_CODE_BAD}"
	fi

	echo "${product_version_list_html}" | \
		grep \
			--only-matching \
			--perl-regexp \
			"${product_version_regex}" | \
		sort --version-sort | \
		tail --lines=1
}

function get_latest_version_from_url {
	curl \
		--max-time 10 \
		--retry 2 \
		--silent \
		"${1}" | \
		grep --only-matching --perl-regexp "${2}" | \
		sort --version-sort | \
		tail --lines=1
}

function get_package_dir_name {
	if is_cms_release
	then
		echo "liferay-cms"
	else
		echo "liferay-dxp"
	fi
}

function get_premium_support_lts_release_branches {
	local year=$(date --date "$(get_today)" +%Y)

	echo "release-$((year - 2)).q1 release-$((year - 1)).q1 release-${year}.q1"
}

function get_product_group_version {
	echo "$(_get_product_version "${1}")" | cut --delimiter='.' --fields=1,2
}

function get_product_name {
	if is_cms_release "${1}"
	then
		echo "cms"
	else
		echo "dxp"
	fi
}

function get_product_version_without_cms_suffix {
	echo "$(_get_product_version "${1}")" | sed --expression "s/-cms//"
}

function get_product_version_without_lts_suffix {
	local product_version=$(_get_product_version "${1}")

	if is_quarterly_release "${product_version}"
	then
		echo "${product_version}" | sed --expression "s/-lts//g"
	else
		echo "${product_version}"
	fi
}

function get_release_candidates_dir_name {
	if is_weekly_cms_release
	then
		echo "liferay-releases-candidates/cms-weekly"
	else
		echo "liferay-releases-candidates"
	fi
}

function get_release_dir_name {
	local product_version=$(_get_product_version "${1}")

	if is_weekly_cms_release
	then
		echo "cms-weekly"
	else
		echo "$(get_product_name "${product_version}")/${product_version}"
	fi
}

function get_release_output {
	if [ -z "${LIFERAY_RELEASE_OUTPUT}" ]
	then
		LIFERAY_RELEASE_OUTPUT="release-candidate"
	fi

	echo "${LIFERAY_RELEASE_OUTPUT}"
}

function get_release_patch_version {
	echo "$(_get_product_version_without_suffix "${1}")" | \
		cut \
			--delimiter='.' \
			--fields=3
}

function get_release_quarter {
	echo "$(_get_product_version "${1}")" | \
		cut --delimiter='.' --fields=2 | \
		tr --delete 'q'
}

function get_release_version {
	local product_version=$(_get_product_version "${1}")

	if is_u_release "${product_version}"
	then
		echo "${product_version}" | cut --delimiter='-' --fields=1
	elif is_quarterly_release "${product_version}"
	then
		echo "${product_version}"
	fi
}

function get_release_version_trivial {
	local product_version=$(_get_product_version "${1}")

	if is_u_release "${product_version}"
	then
		echo "${product_version}" | \
			cut --delimiter='-' --fields=2 | \
			tr --delete 'u'
	fi
}

function get_release_year {
	echo "$(_get_product_version "${1}")" | cut --delimiter='.' --fields=1
}

function get_target_platform_version {
	local product_version=$(_get_product_version "${1}")

	if is_quarterly_release "${product_version}"
	then
		echo "${product_version}" | sed --expression "s/-lts//"
	else
		echo "${product_version}" | \
			sed --expression "s/-u/.u/" | \
			cut --delimiter='-' --fields=1
	fi
}

function get_today {
	if [ "${LIFERAY_RELEASE_TEST_MODE}" == "true" ] && [ -n "${LIFERAY_RELEASE_TEST_DATE}" ]
	then
		echo "${LIFERAY_RELEASE_TEST_DATE}"
	else
		date +%Y-%m-%d
	fi
}

function get_tomcat_bundle_name {
	local product_version=$(_get_product_version "${1}")

	if is_cms_release "${product_version}"
	then
		echo "liferay-cms-tomcat-$(get_product_version_without_cms_suffix "${product_version}")-${_BUILD_TIMESTAMP}"
	else
		echo "liferay-${LIFERAY_RELEASE_PRODUCT_NAME}-tomcat-${product_version}-${_BUILD_TIMESTAMP}"
	fi
}

function has_test_bom_support {
	if is_quarterly_release "${1}" || is_7_4_u_release "${1}"
	then
		return 0
	fi

	return 1
}

function is_7_3_release {
	if [[ "$(_get_product_version "${1}")" == 7.3* ]]
	then
		return 0
	fi

	return 1
}

function is_7_3_u_release {
	if [[ "$(_get_product_version "${1}")" == 7.3.*-u* ]]
	then
		return 0
	fi

	return 1
}

function is_7_4_release {
	if [[ "$(_get_product_version "${1}")" == 7.4* ]]
	then
		return 0
	fi

	return 1
}

function is_7_4_u_release {
	if [[ "$(_get_product_version "${1}")" == 7.4.*-u* ]]
	then
		return 0
	fi

	return 1
}

function is_ai_hub_release {
	if [ -n "${LIFERAY_AI_HUB_RELEASE}" ] && [ "${LIFERAY_AI_HUB_RELEASE}" == "true" ]
	then
		return 0
	elif [[ "$(_get_product_version "${1}")" == *ai-hub* ]]
	then
		return 0
	fi

	return 1
}

function is_cms_release {
	if is_weekly_cms_release ||
	   [ "${LIFERAY_RELEASE_CMS}" == "true" ] ||
	   [[ "$(_get_product_version "${1}")" == *-cms ]] ||
	   [[ "$(_get_product_version "${1}")" == *-cms-* ]]
	then
		return 0
	fi

	return 1
}

function is_early_product_version_than {
	_compare_product_versions "${1}" "early"
}

function is_equals_or_later_product_version_than {
	_compare_product_versions "${1}" "equals_or_later"
}

function is_first_quarterly_release {
	if is_quarterly_release && [[ "$(get_release_patch_version)" -eq 0 ]]
	then
		return 0
	fi

	return 1
}

function is_later_product_version_than {
	_compare_product_versions "${1}" "later"
}

function is_latest_release_candidate_published {
	set_latest_quarterly_product_versions "${1}"

	if [ -z "${_LATEST_QUARTERLY_CANDIDATE_PRODUCT_VERSION}" ] ||
	   [ "${_LATEST_QUARTERLY_CANDIDATE_PRODUCT_VERSION}" == "${_LATEST_QUARTERLY_PRODUCT_VERSION}" ]
	then
		return 0
	fi

	return 1
}

function is_lts_release {
	if [[ "$(_get_product_version "${1}")" == *lts ]]
	then
		return 0
	fi

	return 1
}

function is_nightly_release {
	if [[ "$(_get_product_version "${1}")" == *nightly ]]
	then
		return 0
	fi

	return 1
}

function is_quarterly_release {
	if [[ "$(_get_product_version "${1}")" == *q* ]]
	then
		return 0
	fi

	return 1
}

function is_quarterly_release_docker_image {
	if is_quarterly_release "$( \
		echo "${1}" | \
		cut --delimiter=':' --fields=2 | \
		cut --delimiter='-' --fields=1)"
	then
		return 0
	fi

	return 1
}

function is_release_candidate {
	if [ "${LIFERAY_DOCKER_RELEASE_CANDIDATE}" == "true" ]
	then
		return 0
	fi

	return 1
}

function is_u_release {
	if [[ "$(_get_product_version "${1}")" == *-u* ]]
	then
		return 0
	fi

	return 1
}

function is_u_release_docker_image {
	if is_u_release "$(echo "${1}" | cut --delimiter=':' --fields=2)"
	then
		return 0
	fi

	return 1
}

function is_weekly_cms_release {
	if [ "${LIFERAY_RELEASE_CMS_WEEKLY}" == "true" ]
	then
		return 0
	fi

	return 1
}

function set_actual_product_version {
	_ACTUAL_PRODUCT_VERSION=${1}
}

function set_latest_quarterly_product_versions {
	local product_group_version=${1}

	_LATEST_QUARTERLY_CANDIDATE_PRODUCT_VERSION=$(get_latest_product_version "quarterly-candidate" "${product_group_version}")
	_LATEST_QUARTERLY_PRODUCT_VERSION=$(get_latest_product_version "quarterly" "${product_group_version}")

	if [ -z "${_LATEST_QUARTERLY_CANDIDATE_PRODUCT_VERSION}" ]
	then
		lc_log INFO "There is no release candidate for ${product_group_version}." >&2

		return
	fi

	lc_log INFO "Latest quarterly release candidate product version: ${_LATEST_QUARTERLY_CANDIDATE_PRODUCT_VERSION}" >&2
	lc_log INFO "Latest quarterly release product version: ${_LATEST_QUARTERLY_PRODUCT_VERSION}" >&2
}

function _compare_product_versions {
	local product_version_1

	if [ -n "${_ACTUAL_PRODUCT_VERSION}" ]
	then
		product_version_1=$(_get_product_version_without_suffix "${_ACTUAL_PRODUCT_VERSION}")
	else
		product_version_1=$(_get_product_version_without_suffix)
	fi

	local product_version_2=$(_get_product_version_without_suffix "${1}")

	if [ "${2}" == "equals_or_later" ] &&
	   [ "${product_version_1}" == "${product_version_2}" ]
	then
		return 0
	fi

	local operator_1
	local operator_2

	if [ "${2}" == "early" ]
	then
		operator_1="-lt"
		operator_2="-gt"
	elif [ "${2}" == "equals_or_later" ] || [ "${2}" == "later" ]
	then
		operator_1="-gt"
		operator_2="-lt"
	fi

	if (is_u_release "${product_version_1}" && is_u_release "${product_version_2}")
	then
		if [ "$(get_release_version_trivial "${product_version_1}")" "${operator_1}" "$(get_release_version_trivial "${product_version_2}")" ]
		then
			return 0
		elif [ "$(get_release_version_trivial "${product_version_1}")" "${operator_2}" "$(get_release_version_trivial "${product_version_2}")" ]
		then
			return 1
		fi
	elif is_quarterly_release "${product_version_1}" &&
		 is_quarterly_release "${product_version_2}"
	then
		if [ "$(get_release_year "${product_version_1}")" "${operator_1}" "$(get_release_year "${product_version_2}")" ]
		then
			return 0
		elif [ "$(get_release_year "${product_version_1}")" "${operator_2}" "$(get_release_year "${product_version_2}")" ]
		then
			return 1
		fi

		if [ "$(get_release_quarter "${product_version_1}")" "${operator_1}" "$(get_release_quarter "${product_version_2}")" ]
		then
			return 0
		elif [ "$(get_release_quarter "${product_version_1}")" "${operator_2}" "$(get_release_quarter "${product_version_2}")" ]
		then
			return 1
		fi

		if [ "$(get_release_patch_version "${product_version_1}")" "${operator_1}" "$(get_release_patch_version "${product_version_2}")" ]
		then
			return 0
		elif [ "$(get_release_patch_version "${product_version_1}")" "${operator_2}" "$(get_release_patch_version "${product_version_2}")" ]
		then
			return 1
		fi
	fi

	return 1
}

function _get_product_version {
	if [ -n "${_PRODUCT_VERSION}" ] && [ -z "${1}" ]
	then
		echo "${_PRODUCT_VERSION}"
	else
		echo "${1}"
	fi
}

function _get_product_version_without_suffix {
	local product_version=$(_get_product_version "${1}")

	if is_quarterly_release "${product_version}"
	then
		echo "${product_version}" | cut --delimiter='-' --fields=1
	elif is_u_release "${product_version}"
	then
		echo "${product_version}" | cut --delimiter='-' --fields=1,2
	else
		echo "${product_version}"
	fi
}
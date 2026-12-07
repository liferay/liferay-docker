#!/bin/bash

source ./_release_common.sh
source ./_test_common.sh
source ./test/_test_util.sh

function main {
	set_up

	if [[ "${#}" -eq 1 ]]
	then
		"${1}"
	else
		test_release_common_get_due_date
		test_release_common_get_hotfix_dir_name
		test_release_common_get_latest_product_version
		test_release_common_get_package_dir_name
		test_release_common_get_premium_support_lts_release_branches
		test_release_common_get_product_group_version
		test_release_common_get_product_name
		test_release_common_get_product_version_without_cms_suffix
		test_release_common_get_product_version_without_lts_suffix
		test_release_common_get_product_version_without_suffix
		test_release_common_get_release_candidates_dir_name
		test_release_common_get_release_dir_name
		test_release_common_get_release_output
		test_release_common_get_release_patch_version
		test_release_common_get_release_quarter
		test_release_common_get_release_version
		test_release_common_get_release_version_trivial
		test_release_common_get_release_year
		test_release_common_get_target_platform_version
		test_release_common_get_today
		test_release_common_get_tomcat_bundle_name
		test_release_common_has_test_bom_support
		test_release_common_is_7_3_release
		test_release_common_is_7_3_u_release
		test_release_common_is_7_4_release
		test_release_common_is_7_4_u_release
		test_release_common_is_cms_release
		test_release_common_is_early_product_version_than
		test_release_common_is_equals_or_later_product_version_than
		test_release_common_is_first_quarterly_release
		test_release_common_is_later_product_version_than
		test_release_common_is_latest_release_candidate_published
		test_release_common_is_lts_release
		test_release_common_is_nightly_release
		test_release_common_is_quarterly_release
		test_release_common_is_quarterly_release_docker_image
		test_release_common_is_u_release
		test_release_common_is_u_release_docker_image
		test_release_common_is_weekly_cms_release
		test_release_common_set_latest_quarterly_product_versions
	fi

	tear_down
}

function set_up {
	common_set_up

	export _RELEASE_ROOT_DIR="${PWD}/release"
}

function tear_down {
	unset LIFERAY_RELEASE_CMS
	unset LIFERAY_RELEASE_CMS_WEEKLY
	unset LIFERAY_RELEASE_PRODUCT_NAME
	unset LIFERAY_RELEASE_TEST_MODE
	unset _ACTUAL_PRODUCT_VERSION
	unset _LATEST_QUARTERLY_CANDIDATE_PRODUCT_VERSION
	unset _LATEST_QUARTERLY_PRODUCT_VERSION
	unset _PRODUCT_VERSION
}

function test_release_common_get_due_date {
	_test_release_common_get_due_date "1" "2024-02-28" "2024-02-29"
	_test_release_common_get_due_date "1" "2024-02-29" "2024-03-01"
	_test_release_common_get_due_date "1" "2025-01-31" "2025-02-03"
	_test_release_common_get_due_date "1" "2025-06-06" "2025-06-09"
	_test_release_common_get_due_date "1" "2025-12-31" "2026-01-01"
	_test_release_common_get_due_date "2" "2025-06-04" "2025-06-06"
	_test_release_common_get_due_date "3" "2025-06-05" "2025-06-10"
}

function test_release_common_get_hotfix_dir_name {
	_test_release_common_get_hotfix_dir_name "2026.q4.0" "2026.q4.0"
	_test_release_common_get_hotfix_dir_name "2026.q4.0-cms" "cms/2026.q4.0-cms"
	_test_release_common_get_hotfix_dir_name "2027.q1.0-lts" "2027.q1.0-lts"
	_test_release_common_get_hotfix_dir_name "2027.q1.0-lts-cms" "cms/2027.q1.0-lts-cms"
}

function test_release_common_get_latest_product_version {
	_test_release_common_get_latest_product_version "dxp" "" "7.4.13-u112"
	_test_release_common_get_latest_product_version "ga" "" "7.4.3.132-ga132"
	_test_release_common_get_latest_product_version "lts" "" "2025.q1.8-lts"
	_test_release_common_get_latest_product_version "quarterly" "" "2025.q2.8"
	_test_release_common_get_latest_product_version "quarterly" "2024.q4" "2024.q4.6"
	_test_release_common_get_latest_product_version "quarterly" "2025.q1" "2025.q1.8-lts"
	_test_release_common_get_latest_product_version "quarterly-candidate" "" "2025.q2.8"
	_test_release_common_get_latest_product_version "quarterly-candidate" "2024.q1" "2024.q1.21"
	_test_release_common_get_latest_product_version "quarterly-candidate" "2025.q1" "2025.q1.18-lts"

	add_release_to_test_dependency "2026.q4.0-ai-hub" "release/test-dependencies/actual/dxp.html"
	add_release_to_test_dependency "2026.q4.0-ai-hub-1790963992" "release/test-dependencies/actual/release-candidates.html"
	add_release_to_test_dependency "2026.q4.0-cms" "release/test-dependencies/actual/dxp.html"
	add_release_to_test_dependency "2026.q4.0-cms-1790963992" "release/test-dependencies/actual/release-candidates.html"
	add_release_to_test_dependency "2027.q1.0-lts-cms" "release/test-dependencies/actual/dxp.html"
	add_release_to_test_dependency "2027.q1.0-lts-cms-1790963992" "release/test-dependencies/actual/release-candidates.html"

	_test_release_common_get_latest_product_version "quarterly" "" "2025.q2.8"
	_test_release_common_get_latest_product_version "quarterly" "2026.q4" ""
	_test_release_common_get_latest_product_version "quarterly" "2027.q1" ""
	_test_release_common_get_latest_product_version "quarterly-candidate" "" "2025.q2.8"
	_test_release_common_get_latest_product_version "quarterly-candidate" "2026.q4" ""
	_test_release_common_get_latest_product_version "quarterly-candidate" "2027.q1" ""

	git restore release/test-dependencies/actual/dxp.html release/test-dependencies/actual/release-candidates.html
}

function test_release_common_get_package_dir_name {
	_test_release_common_get_package_dir_name "2026.q4.0" "liferay-dxp"
	_test_release_common_get_package_dir_name "2026.q4.0-cms" "liferay-cms"
	_test_release_common_get_package_dir_name "7.4.13-u154" "liferay-dxp"
	_test_release_common_get_package_dir_name "7.4.13-u154-cms" "liferay-cms"
}

function test_release_common_get_premium_support_lts_release_branches {
	_test_release_common_get_premium_support_lts_release_branches "2026-01-15" "release-2024.q1 release-2025.q1 release-2026.q1"
	_test_release_common_get_premium_support_lts_release_branches "2027-08-01" "release-2025.q1 release-2026.q1 release-2027.q1"
	_test_release_common_get_premium_support_lts_release_branches "2028-07-01" "release-2026.q1 release-2027.q1 release-2028.q1"
}

function test_release_common_get_product_group_version {
	_test_release_common_get_product_group_version "2025.q1.0-lts" "2025.q1"
	_test_release_common_get_product_group_version "7.4.13-u149-ai-hub" "7.4"
	_test_release_common_get_product_group_version "7.4.13.nightly" "7.4"
}

function test_release_common_get_product_name {
	_test_release_common_get_product_name "2025.q1.0-lts" "dxp"
	_test_release_common_get_product_name "2026.q4.0-cms" "cms"
	_test_release_common_get_product_name "7.4.13-u124" "dxp"
	_test_release_common_get_product_name "7.4.13-u155-cms" "cms"
	_test_release_common_get_product_name "7.4.13.nightly" "dxp"
}

function test_release_common_get_product_version_without_cms_suffix {
	_test_release_common_get_product_version_without_cms_suffix "2026.q4.0" "2026.q4.0"
	_test_release_common_get_product_version_without_cms_suffix "2026.q4.0-cms" "2026.q4.0"
	_test_release_common_get_product_version_without_cms_suffix "2027.q1.0-lts" "2027.q1.0-lts"
	_test_release_common_get_product_version_without_cms_suffix "2027.q1.0-lts-cms" "2027.q1.0-lts"
	_test_release_common_get_product_version_without_cms_suffix "7.4.13-u154" "7.4.13-u154"
	_test_release_common_get_product_version_without_cms_suffix "7.4.13-u154-cms" "7.4.13-u154"
}

function test_release_common_get_product_version_without_lts_suffix {
	_test_release_common_get_product_version_without_lts_suffix "2024.q1.12" "2024.q1.12"
	_test_release_common_get_product_version_without_lts_suffix "2025.q1.0-lts" "2025.q1.0"
	_test_release_common_get_product_version_without_lts_suffix "7.4.13-u136" "7.4.13-u136"
	_test_release_common_get_product_version_without_lts_suffix "7.4.13-u149-ai-hub" "7.4.13-u149-ai-hub"
	_test_release_common_get_product_version_without_lts_suffix "7.4.3.132-ga132" "7.4.3.132-ga132"
}

function test_release_common_get_product_version_without_suffix {
	_test_release_common_get_product_version_without_suffix "2025.q1.0-lts" "2025.q1.0"
	_test_release_common_get_product_version_without_suffix "2025.q2.0" "2025.q2.0"
	_test_release_common_get_product_version_without_suffix "2026.q4.0-cms" "2026.q4.0"
	_test_release_common_get_product_version_without_suffix "7.4.13-u134" "7.4.13-u134"
	_test_release_common_get_product_version_without_suffix "7.4.13-u149-ai-hub" "7.4.13-u149"
	_test_release_common_get_product_version_without_suffix "7.4.13-u154-cms" "7.4.13-u154"
}

function test_release_common_get_release_candidates_dir_name {
	_test_release_common_get_release_candidates_dir_name "liferay-releases-candidates"

	LIFERAY_RELEASE_CMS_WEEKLY="true"

	_test_release_common_get_release_candidates_dir_name "liferay-releases-candidates/cms-weekly"

	unset LIFERAY_RELEASE_CMS_WEEKLY
}

function test_release_common_get_release_dir_name {
	_test_release_common_get_release_dir_name "2026.q4.0" "dxp/2026.q4.0"
	_test_release_common_get_release_dir_name "2026.q4.0-cms" "cms/2026.q4.0-cms"
	_test_release_common_get_release_dir_name "7.4.13-u154-cms" "cms/7.4.13-u154-cms"

	LIFERAY_RELEASE_CMS_WEEKLY="true"

	_test_release_common_get_release_dir_name "7.4.13-u154-cms" "cms-weekly"

	unset LIFERAY_RELEASE_CMS_WEEKLY
}

function test_release_common_get_release_output {
	_test_release_common_get_release_output "" "release-candidate"
	_test_release_common_get_release_output "hotfix" "hotfix"
	_test_release_common_get_release_output "nightly" "nightly"
	_test_release_common_get_release_output "release" "release"
}

function test_release_common_get_release_patch_version {
	_test_release_common_get_release_patch_version "2023.q4.3" "3"
	_test_release_common_get_release_patch_version "2024.q3.7" "7"
	_test_release_common_get_release_patch_version "2025.q1.13-lts" "13"
	_test_release_common_get_release_patch_version "2025.q2.0" "0"
	_test_release_common_get_release_patch_version "2026.q4.0-cms" "0"
}

function test_release_common_get_release_quarter {
	_test_release_common_get_release_quarter "2023.q4.3" "4"
	_test_release_common_get_release_quarter "2024.q3.7" "3"
	_test_release_common_get_release_quarter "2025.q1.1-lts" "1"
	_test_release_common_get_release_quarter "2025.q2.0" "2"
}

function test_release_common_get_release_version {
	_test_release_common_get_release_version "2025.q1.13-lts" "2025.q1.13-lts"
	_test_release_common_get_release_version "2025.q2.0" "2025.q2.0"
	_test_release_common_get_release_version "7.3.10-u36" "7.3.10"
	_test_release_common_get_release_version "7.4.13-u134" "7.4.13"
	_test_release_common_get_release_version "7.4.13-u134-ai-hub" "7.4.13"
}

function test_release_common_get_release_version_trivial {
	_test_release_common_get_release_version_trivial "7.3.10-u36" "36"
	_test_release_common_get_release_version_trivial "7.4.13-u134" "134"
	_test_release_common_get_release_version_trivial "7.4.13-u134-ai-hub" "134"
}

function test_release_common_get_release_year {
	_PRODUCT_VERSION="2025.q1.0-lts"

	assert_equals "$(get_release_year)" "2025"
}

function test_release_common_get_target_platform_version {
	_test_release_common_get_target_platform_version "2024.q4.2" "2024.q4.2"
	_test_release_common_get_target_platform_version "2025.q1.0-lts" "2025.q1.0"
	_test_release_common_get_target_platform_version "7.4.13-u149-ai-hub" "7.4.13.u149"
	_test_release_common_get_target_platform_version "7.4.13-u75" "7.4.13.u75"
	_test_release_common_get_target_platform_version "7.4.3.129-ga129" "7.4.3.129"
}

function test_release_common_get_today {
	_test_release_common_get_today "2026-08-13" "2026-08-13"
	_test_release_common_get_today "" "$(date +%Y-%m-%d)"
}

function test_release_common_get_tomcat_bundle_name {
	LIFERAY_RELEASE_PRODUCT_NAME="dxp"
	_BUILD_TIMESTAMP="1234567890"

	_test_release_common_get_tomcat_bundle_name "2026.q1.0-lts" "liferay-dxp-tomcat-2026.q1.0-lts-1234567890"
	_test_release_common_get_tomcat_bundle_name "2026.q4.0-cms" "liferay-cms-tomcat-2026.q4.0-1234567890"
	_test_release_common_get_tomcat_bundle_name "7.4.13-u154" "liferay-dxp-tomcat-7.4.13-u154-1234567890"
	_test_release_common_get_tomcat_bundle_name "7.4.13-u154-cms" "liferay-cms-tomcat-7.4.13-u154-1234567890"

	LIFERAY_RELEASE_CMS="true"

	_test_release_common_get_tomcat_bundle_name "7.4.13-u154" "liferay-cms-tomcat-7.4.13-u154-1234567890"

	unset LIFERAY_RELEASE_CMS
	unset LIFERAY_RELEASE_PRODUCT_NAME
	unset _BUILD_TIMESTAMP
}

function test_release_common_has_test_bom_support {
	_test_release_common_has_test_bom_support "2024.q2.6" "0"
	_test_release_common_has_test_bom_support "2025.q1.2-lts" "0"
	_test_release_common_has_test_bom_support "7.3.10-u36" "1"
	_test_release_common_has_test_bom_support "7.4.13-u147" "0"
	_test_release_common_has_test_bom_support "7.4.3.132-ga132" "1"
}

function test_release_common_is_7_3_release {
	_test_release_common_is_7_3_release "7.3.10-u36" "0"
	_test_release_common_is_7_3_release "7.3.7-ga8" "0"
	_test_release_common_is_7_3_release "7.4.13-u132" "1"
	_test_release_common_is_7_3_release "7.4.3.132-ga132" "1"
}

function test_release_common_is_7_3_u_release {
	_test_release_common_is_7_3_u_release "7.3.10-u36" "0"
	_test_release_common_is_7_3_u_release "7.3.7-ga8" "1"
	_test_release_common_is_7_3_u_release "7.4.13-u132" "1"
	_test_release_common_is_7_3_u_release "7.4.3.132-ga132" "1"
}

function test_release_common_is_7_4_release {
	_test_release_common_is_7_4_release "7.3.10-u36" "1"
	_test_release_common_is_7_4_release "7.3.7-ga8" "1"
	_test_release_common_is_7_4_release "7.4.13-u132" "0"
	_test_release_common_is_7_4_release "7.4.3.132-ga132" "0"
}

function test_release_common_is_7_4_u_release {
	_test_release_common_is_7_4_u_release "7.3.10-u3" "1"
	_test_release_common_is_7_4_u_release "7.3.10-u36" "1"
	_test_release_common_is_7_4_u_release "7.4.0-ga1" "1"
	_test_release_common_is_7_4_u_release "7.4.13-u134" "0"
	_test_release_common_is_7_4_u_release "7.4.13-u149-ai-hub" "0"
}

function test_release_common_is_cms_release {
	_test_release_common_is_cms_release "2026.q4.0" "1"
	_test_release_common_is_cms_release "7.4.13-u152" "1"
	_test_release_common_is_cms_release "7.4.13-u152-ai-hub" "1"
	_test_release_common_is_cms_release "7.4.13-u152-cms" "0"
	_test_release_common_is_cms_release "7.4.13-u152-cms-1790963992" "0"

	LIFERAY_RELEASE_CMS="true"

	_test_release_common_is_cms_release "7.4.13-u152" "0"

	unset LIFERAY_RELEASE_CMS

	LIFERAY_RELEASE_CMS_WEEKLY="true"

	_test_release_common_is_cms_release "7.4.13-u152" "0"

	unset LIFERAY_RELEASE_CMS_WEEKLY
}

function test_release_common_is_early_product_version_than {
	_test_release_common_is_early_product_version_than "2023.q3.3" "2025.q2.0" "0"
	_test_release_common_is_early_product_version_than "2024.q4.7" "2025.q1.0-lts" "0"
	_test_release_common_is_early_product_version_than "2025.q1.0-lts" "2025.q1.1-lts" "0"
	_test_release_common_is_early_product_version_than "2025.q1.1-lts" "2025.q1.0-lts" "1"
	_test_release_common_is_early_product_version_than "2026.q4.0-cms" "2026.q4.0" "1"
	_test_release_common_is_early_product_version_than "7.3.10-u35" "7.3.10-u36" "0"
	_test_release_common_is_early_product_version_than "7.3.10-u36" "7.3.10-u35" "1"
	_test_release_common_is_early_product_version_than "7.4.13-u134" "7.4.13-u135" "0"
	_test_release_common_is_early_product_version_than "7.4.13-u135" "7.4.13-u134" "1"
	_test_release_common_is_early_product_version_than "7.4.13-u149-ai-hub" "7.4.13-u150" "0"
	_test_release_common_is_early_product_version_than "7.4.13-u150-ai-hub" "7.4.13-u149" "1"
}

function test_release_common_is_equals_or_later_product_version_than {
	_test_release_common_is_equals_or_later_product_version_than "2025.q1.0-lts" "2025.q1.1-lts" "1"
	_test_release_common_is_equals_or_later_product_version_than "2025.q2.0" "2023.q3.3" "0"
	_test_release_common_is_equals_or_later_product_version_than "2025.q4.10" "2026.q1.0-lts" "1"
	_test_release_common_is_equals_or_later_product_version_than "2026.q1.0-lts" "2026.q1.0" "0"
	_test_release_common_is_equals_or_later_product_version_than "2026.q1.0-lts" "2026.q1.0-lts" "0"
	_test_release_common_is_equals_or_later_product_version_than "2026.q4.0" "2026.q4.0-cms" "0"
	_test_release_common_is_equals_or_later_product_version_than "2026.q4.0-cms" "2026.q4.0" "0"
	_test_release_common_is_equals_or_later_product_version_than "7.4.13-u133" "7.4.13-u134" "1"
	_test_release_common_is_equals_or_later_product_version_than "7.4.13-u134" "7.4.13-u134" "0"
	_test_release_common_is_equals_or_later_product_version_than "7.4.13-u135" "7.4.13-u134" "0"
	_test_release_common_is_equals_or_later_product_version_than "7.4.13-u149-ai-hub" "7.4.13-u149" "0"
	_test_release_common_is_equals_or_later_product_version_than "7.4.13-u149-ai-hub" "7.4.13-u150" "1"
	_test_release_common_is_equals_or_later_product_version_than "7.4.13-u154" "2026.q4.0" "1"
	_test_release_common_is_equals_or_later_product_version_than "7.4.13-u154-cms" "7.4.13-u154" "0"
}

function test_release_common_is_first_quarterly_release {
	_test_release_common_is_first_quarterly_release "2025.q1.0-lts" "0"
	_test_release_common_is_first_quarterly_release "2025.q3.0" "0"
	_test_release_common_is_first_quarterly_release "2025.q3.12" "1"
	_test_release_common_is_first_quarterly_release "7.3.10-u36" "1"
	_test_release_common_is_first_quarterly_release "7.4.0-ga1" "1"
	_test_release_common_is_first_quarterly_release "7.4.13-u134" "1"
}

function test_release_common_is_later_product_version_than {
	_test_release_common_is_later_product_version_than "2025.q1.0-lts" "2024.q4.7" "0"
	_test_release_common_is_later_product_version_than "2025.q1.0-lts" "2025.q1.1-lts" "1"
	_test_release_common_is_later_product_version_than "2025.q1.1-lts" "2025.q1.0-lts" "0"
	_test_release_common_is_later_product_version_than "2025.q2.0" "2023.q3.3" "0"
	_test_release_common_is_later_product_version_than "2026.q4.0-cms" "2026.q4.0" "1"
	_test_release_common_is_later_product_version_than "7.3.10-u35" "7.3.10-u36" "1"
	_test_release_common_is_later_product_version_than "7.3.10-u36" "7.3.10-u35" "0"
	_test_release_common_is_later_product_version_than "7.4.13-u134" "7.4.13-u135" "1"
	_test_release_common_is_later_product_version_than "7.4.13-u135" "7.4.13-u134" "0"
	_test_release_common_is_later_product_version_than "7.4.13-u149-ai-hub" "7.4.13-u150" "1"
	_test_release_common_is_later_product_version_than "7.4.13-u150-ai-hub" "7.4.13-u149" "0"
	_test_release_common_is_later_product_version_than "7.4.13-u154-cms" "7.4.13-u154" "1"
}

function test_release_common_is_latest_release_candidate_published {
	_test_release_common_is_latest_release_candidate_published "" "0"
	_test_release_common_is_latest_release_candidate_published "2023.q1" "0"
	_test_release_common_is_latest_release_candidate_published "2024.q1" "1"
	_test_release_common_is_latest_release_candidate_published "2024.q4" "0"
	_test_release_common_is_latest_release_candidate_published "2025.q1" "1"
	_test_release_common_is_latest_release_candidate_published "2025.q2" "0"

	add_release_to_test_dependency "2025.q2.9-1234567890" "release/test-dependencies/actual/release-candidates.html"

	_test_release_common_is_latest_release_candidate_published "" "1"
	_test_release_common_is_latest_release_candidate_published "2025.q2" "1"

	git restore release/test-dependencies/actual/release-candidates.html
}

function test_release_common_is_lts_release {
	_test_release_common_is_lts_release "2023.q4.3" "1"
	_test_release_common_is_lts_release "2024.q3.7" "1"
	_test_release_common_is_lts_release "2025.q1.1-lts" "0"
	_test_release_common_is_lts_release "2025.q2.0" "1"
}

function test_release_common_is_nightly_release {
	_test_release_common_is_nightly_release "2025.q1.0-lts" "1"
	_test_release_common_is_nightly_release "7.4.13-u134" "1"
	_test_release_common_is_nightly_release "7.4.13.nightly" "0"
	_test_release_common_is_nightly_release "7.4.3.132-ga132" "1"
}

function test_release_common_is_quarterly_release {
	_test_release_common_is_quarterly_release "2025.q1.0-lts" "0"
	_test_release_common_is_quarterly_release "7.4.13-u134" "1"
	_test_release_common_is_quarterly_release "7.4.3.112-ga112" "1"
}

function test_release_common_is_quarterly_release_docker_image {
	_test_release_common_is_quarterly_release_docker_image "liferay/dxp:7.4.13-u134" "1"
	_test_release_common_is_quarterly_release_docker_image "liferay/dxp:7.4.13.nightly" "1"
	_test_release_common_is_quarterly_release_docker_image "liferay/dxp:2025.q2.5-123456789" "0"
	_test_release_common_is_quarterly_release_docker_image "liferay/release-candidates:2025.q1.12-123456789" "0"
}

function test_release_common_is_u_release {
	_test_release_common_is_u_release "2025.q1.0-lts" "1"
	_test_release_common_is_u_release "7.3.10-u2" "0"
	_test_release_common_is_u_release "7.4.0-ga1" "1"
	_test_release_common_is_u_release "7.4.13-u1" "0"
	_test_release_common_is_u_release "7.4.13-u149-ai-hub" "0"
}

function test_release_common_is_u_release_docker_image {
	_test_release_common_is_u_release_docker_image "liferay/dxp:7.4.13-u134" "0"
	_test_release_common_is_u_release_docker_image "liferay/release-candidates:7.4.13-u134-123456789" "0"
	_test_release_common_is_u_release_docker_image "liferay/release-candidates:7.3.10-u36-123456789" "0"
	_test_release_common_is_u_release_docker_image "liferay/release-candidates:2025.q1.12-123456789" "1"
}

function test_release_common_is_weekly_cms_release {
	_test_release_common_is_weekly_cms_release "1"

	LIFERAY_RELEASE_CMS_WEEKLY="true"

	_test_release_common_is_weekly_cms_release "0"

	unset LIFERAY_RELEASE_CMS_WEEKLY
}

function test_release_common_set_latest_quarterly_product_versions {
	_test_release_common_set_latest_quarterly_product_versions "" "2025.q2.8" "2025.q2.8"
	_test_release_common_set_latest_quarterly_product_versions "2023.q1" "" ""
	_test_release_common_set_latest_quarterly_product_versions "2024.q1" "2024.q1.21" ""
	_test_release_common_set_latest_quarterly_product_versions "2024.q4" "" "2024.q4.6"
	_test_release_common_set_latest_quarterly_product_versions "2025.q1" "2025.q1.18-lts" "2025.q1.8-lts"
	_test_release_common_set_latest_quarterly_product_versions "2025.q2" "2025.q2.8" "2025.q2.8"
}

function _test_release_common_get_due_date {
	LIFERAY_RELEASE_TEST_DATE=${2}

	assert_equals \
		"$(get_due_date "${1}")" \
		"${3}"

	unset LIFERAY_RELEASE_TEST_DATE
}

function _test_release_common_get_hotfix_dir_name {
	_PRODUCT_VERSION=${1}

	assert_equals "$(get_hotfix_dir_name)" "${2}"
}

function _test_release_common_get_latest_product_version {
	assert_equals \
		"$(get_latest_product_version "${1}" "${2}")" \
		"${3}"
}

function _test_release_common_get_package_dir_name {
	_PRODUCT_VERSION=${1}

	assert_equals "$(get_package_dir_name)" "${2}"
}

function _test_release_common_get_premium_support_lts_release_branches {
	LIFERAY_RELEASE_TEST_DATE=${1}

	assert_equals \
		"$(get_premium_support_lts_release_branches)" \
		"${2}"

	unset LIFERAY_RELEASE_TEST_DATE
}

function _test_release_common_get_product_group_version {
	_PRODUCT_VERSION=${1}

	assert_equals "$(get_product_group_version)" "${2}"
}

function _test_release_common_get_product_name {
	assert_equals "$(get_product_name "${1}")" "${2}"
}

function _test_release_common_get_product_version_without_cms_suffix {
	assert_equals "$(get_product_version_without_cms_suffix "${1}")" "${2}"
}

function _test_release_common_get_product_version_without_lts_suffix {
	assert_equals "$(get_product_version_without_lts_suffix "${1}")" "${2}"
}

function _test_release_common_get_product_version_without_suffix {
	_PRODUCT_VERSION=${1}

	assert_equals "$(_get_product_version_without_suffix)" "${2}"
}

function _test_release_common_get_release_candidates_dir_name {
	assert_equals "$(get_release_candidates_dir_name)" "${1}"
}

function _test_release_common_get_release_dir_name {
	_PRODUCT_VERSION=${1}

	assert_equals "$(get_release_dir_name)" "${2}"
}

function _test_release_common_get_release_output {
	LIFERAY_RELEASE_OUTPUT=${1}

	assert_equals "$(get_release_output)" "${2}"

	unset LIFERAY_RELEASE_OUTPUT
}

function _test_release_common_get_release_patch_version {
	_PRODUCT_VERSION=${1}

	assert_equals "$(get_release_patch_version)" "${2}"
}

function _test_release_common_get_release_quarter {
	_PRODUCT_VERSION=${1}

	assert_equals "$(get_release_quarter)" "${2}"
}

function _test_release_common_get_release_version {
	_PRODUCT_VERSION=${1}

	assert_equals "$(get_release_version)" "${2}"
}

function _test_release_common_get_release_version_trivial {
	_PRODUCT_VERSION=${1}

	assert_equals "$(get_release_version_trivial)" "${2}"
}

function _test_release_common_get_target_platform_version {
	_PRODUCT_VERSION=${1}

	assert_equals "$(get_target_platform_version)" "${2}"
}

function _test_release_common_get_today {
	LIFERAY_RELEASE_TEST_DATE=${1}

	assert_equals "$(get_today)" "${2}"

	unset LIFERAY_RELEASE_TEST_DATE
}

function _test_release_common_get_tomcat_bundle_name {
	_PRODUCT_VERSION=${1}

	assert_equals "$(get_tomcat_bundle_name)" "${2}"
}

function _test_release_common_has_test_bom_support {
	has_test_bom_support "${1}"

	assert_equals "${?}" "${2}"
}

function _test_release_common_is_7_3_release {
	is_7_3_release "${1}"

	assert_equals "${?}" "${2}"
}

function _test_release_common_is_7_3_u_release {
	is_7_3_u_release "${1}"

	assert_equals "${?}" "${2}"
}

function _test_release_common_is_7_4_release {
	is_7_4_release "${1}"

	assert_equals "${?}" "${2}"
}

function _test_release_common_is_7_4_u_release {
	is_7_4_u_release "${1}"

	assert_equals "${?}" "${2}"
}

function _test_release_common_is_cms_release {
	is_cms_release "${1}"

	assert_equals "${?}" "${2}"
}

function _test_release_common_is_early_product_version_than {
	_PRODUCT_VERSION=${1}

	is_early_product_version_than "${2}"

	assert_equals "${?}" "${3}"
}

function _test_release_common_is_equals_or_later_product_version_than {
	_PRODUCT_VERSION=${1}

	is_equals_or_later_product_version_than "${2}"

	assert_equals "${?}" "${3}"
}

function _test_release_common_is_first_quarterly_release {
	_PRODUCT_VERSION=${1}

	is_first_quarterly_release

	assert_equals "${?}" "${2}"
}

function _test_release_common_is_later_product_version_than {
	_PRODUCT_VERSION=${1}

	is_later_product_version_than "${2}"

	assert_equals "${?}" "${3}"
}

function _test_release_common_is_latest_release_candidate_published {
	is_latest_release_candidate_published "${1}" 2> /dev/null

	assert_equals "${?}" "${2}"
}

function _test_release_common_is_lts_release {
	is_lts_release "${1}"

	assert_equals "${?}" "${2}"
}

function _test_release_common_is_nightly_release {
	is_nightly_release "${1}"

	assert_equals "${?}" "${2}"
}

function _test_release_common_is_quarterly_release {
	is_quarterly_release "${1}"

	assert_equals "${?}" "${2}"
}

function _test_release_common_is_quarterly_release_docker_image {
	is_quarterly_release_docker_image "${1}"

	assert_equals "${?}" "${2}"
}

function _test_release_common_is_u_release {
	is_u_release "${1}"

	assert_equals "${?}" "${2}"
}

function _test_release_common_is_u_release_docker_image {
	is_u_release_docker_image "${1}"

	assert_equals "${?}" "${2}"
}

function _test_release_common_is_weekly_cms_release {
	is_weekly_cms_release

	assert_equals "${?}" "${1}"
}

function _test_release_common_set_latest_quarterly_product_versions {
	set_latest_quarterly_product_versions "${1}" 2> /dev/null

	assert_equals \
		"${_LATEST_QUARTERLY_CANDIDATE_PRODUCT_VERSION}" \
		"${2}" \
		"${_LATEST_QUARTERLY_PRODUCT_VERSION}" \
		"${3}"
}

main "${@}"
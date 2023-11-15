#!/bin/bash

source build-common.sh

test_check_tarballs_by_version () {
  echo "test check_tarballs_by_version(): version filtering"
  S6_OL_VERSION="2.0.0.0";   (check_tarballs_by_version > /dev/null) && echo "PASSED" || echo "FAIL"
  S6_OL_VERSION="2.9.9.9";   (check_tarballs_by_version > /dev/null) && echo "PASSED" || echo "FAIL"
  S6_OL_VERSION="3.0.0.0";   (check_tarballs_by_version > /dev/null) && echo "FAIL" || echo "PASSED"
  S6_OL_VERSION="3.0.1.0";   (check_tarballs_by_version > /dev/null) && echo "PASSED" || echo "FAIL"
  S6_OL_VERSION="3.1.0.2";   (check_tarballs_by_version > /dev/null) && echo "PASSED" || echo "FAIL"
  S6_OL_VERSION="3.1.0.2-1"; (check_tarballs_by_version > /dev/null) && echo "FAIL" || echo "PASSED"
  S6_OL_VERSION="3.1.6.0";   (check_tarballs_by_version > /dev/null) && echo "PASSED" || echo "FAIL"
  unset S6_OL_VERSION
}

test_check_supervision_by_version () {
  echo "test check_supervision_by_version()"
  S6_OL_MAJOR_VERSION="3"; S6_OL_SUPERVISION="s6rcd"; (check_supervision_by_version > /dev/null) && echo "PASSED" || echo "FAIL"
  S6_OL_MAJOR_VERSION="3"; S6_OL_SUPERVISION="svcsd"; (check_supervision_by_version > /dev/null) && echo "PASSED" || echo "FAIL"
  S6_OL_MAJOR_VERSION="2"; S6_OL_SUPERVISION="s6rcd"; (check_supervision_by_version > /dev/null) && echo "FAIL" || echo "PASSED"
  S6_OL_MAJOR_VERSION="2"; S6_OL_SUPERVISION="svcsd"; (check_supervision_by_version > /dev/null) && echo "PASSED" || echo "FAIL"
  unset S6_OL_MAJOR_VERSION
  unset S6_OL_SUPERVISION

}

test_check_config_values () {
  echo "test check_config_values(): supervisor versions"
  S6_OL_VERSION="3.1.6.0"; S6_OL_MAJOR_VERSION="3"; S6_OL_SUPERVISION="s6rcd"; (check_config_values > /dev/null) && echo "PASSED" || echo "FAIL"
  S6_OL_VERSION="3.1.6.0"; S6_OL_MAJOR_VERSION="3"; S6_OL_SUPERVISION="svcsd"; (check_config_values > /dev/null) && echo "PASSED" || echo "FAIL"
  S6_OL_VERSION="3.0.0.0"; S6_OL_MAJOR_VERSION="3"; S6_OL_SUPERVISION="s6rcd"; (check_config_values > /dev/null) && echo "FAIL" || echo "PASSED"
  S6_OL_VERSION="2.0.0.0"; S6_OL_MAJOR_VERSION="2"; S6_OL_SUPERVISION="s6rcd"; (check_config_values > /dev/null) && echo "FAIL" || echo "PASSED"
  S6_OL_VERSION="2.0.0.0"; S6_OL_MAJOR_VERSION="2"; S6_OL_SUPERVISION="svcsd"; (check_config_values > /dev/null) && echo "PASSED" || echo "FAIL"
  unset S6_OL_VERSION
  unset S6_OL_MAJOR_VERSION
  unset S6_OL_SUPERVISION
}

test_get_s6_major_version () {
  echo "test get_s6_major_version(): supervisor versions"
  S6_OL_VERSION="3.0.0.0"; [[ "$(get_s6_major_version)" == "3" ]] && echo "PASSED" || echo "FAIL"
  S6_OL_VERSION="2.0.0.0"; [[ "$(get_s6_major_version)" == "2" ]] && echo "PASSED" || echo "FAIL"
  unset S6_OL_VERSION
}

test_get_s6_version_flag () {
  echo "test get_s6_version_flag ((): supervisor versions"
  S6_OL_VERSION="3.1.0.0"; [[ "$(get_s6_version_flag)" == "no_ver"  ]] && echo "PASSED" || echo "FAIL"
  S6_OL_VERSION="3.0.1.0"; [[ "$(get_s6_version_flag)" == "has_ver" ]] && echo "PASSED" || echo "FAIL"
  S6_OL_VERSION="3.0.0.0"; [[ "$(get_s6_version_flag)" == "has_ver" ]] && echo "PASSED" || echo "FAIL"
  S6_OL_VERSION="2.9.9.9"; [[ "$(get_s6_version_flag)" == "no_ver"  ]] && echo "PASSED" || echo "FAIL"
  unset S6_OL_VERSION
}

test_check_tarballs_by_version
test_check_supervision_by_version
test_check_config_values
test_get_s6_major_version
test_get_s6_version_flag

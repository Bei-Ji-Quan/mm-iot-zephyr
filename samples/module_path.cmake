# SPDX-License-Identifier: Apache-2.0

# Resolve aliases so Zephyr uses the same path when naming module libraries.
get_filename_component(HELTEC_MODULE_ROOT "${CMAKE_CURRENT_LIST_DIR}/.." REALPATH)
list(APPEND ZEPHYR_EXTRA_MODULES "${HELTEC_MODULE_ROOT}")
list(APPEND BOARD_ROOT "${HELTEC_MODULE_ROOT}")

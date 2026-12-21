# Copyright (c) 2026
# SPDX-License-Identifier: Apache-2.0

if(CONFIG_SOC_NRF54LM20A_CPUAPP OR CONFIG_SOC_NRF54LM20B_CPUAPP)
  # External SWD/J-Link probe (fallback).
  board_runner_args(jlink "--device=nRF54LM20A_M33" "--speed=4000")

  # Onboard SAMD11 CMSIS-DAP debugger (default). pyOCD 0.42 has no native
  # nrf54lm20a target, so register it at runtime via the user script.
  board_runner_args(pyocd "--target=nrf54lm20a")
  board_runner_args(pyocd "--tool-opt=--script=${CMAKE_CURRENT_LIST_DIR}/support/pyocd-nrf54lm20a.py")
endif()

# Include pyocd first: board_set_flasher_ifnset() makes it the default runner
# (the onboard SAMD11), while jlink/nrfutil remain available via --runner.
include(${ZEPHYR_BASE}/boards/common/pyocd.board.cmake)
include(${ZEPHYR_BASE}/boards/common/nrfutil.board.cmake)
include(${ZEPHYR_BASE}/boards/common/jlink.board.cmake)

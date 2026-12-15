# Copyright 2026 ETH Zurich and University of Bologna.
# Licensed under the Apache License, Version 2.0, see LICENSE for details.
# SPDX-License-Identifier: Apache-2.0
#
# Triplicated SPI host and I2C (spi_host_periphTMR, i2c_periphTMR), generated with tmrg-sv
# (https://iis-git.ee.ethz.ch/kberszin/slang-tmrg, branch kberszin/cells-postfix cad9a983).
#   make -C src/tmr    regenerate generated/ (checked in)
# The sources are copied to $(BUILD) and the FIFO depths set there. Modules both IPs use are
# emitted once and must be identical.

BENDER  ?= bender
TMRG_SV ?= tmrg-sv

ROOT := ../..
OT   := $(abspath $(ROOT)/src)
RI   := $(shell cd $(ROOT) && $(BENDER) path register_interface)
CC   := $(shell cd $(ROOT) && $(BENDER) path common_cells)
TC   := $(shell cd $(ROOT) && $(BENDER) path tech_cells_generic)

BUILD ?= build
GEN   := generated

# FIFO depths (upstream: SPI host 72 TX / 64 RX words, I2C 64 entries)
SPI_TX_DEPTH   ?= 8
SPI_RX_DEPTH   ?= 8
I2C_FIFO_DEPTH ?= 8

IPS := spi_host i2c

REG := $(RI)/vendor/lowrisc_opentitan/src/prim_subreg_arb.sv \
  $(RI)/vendor/lowrisc_opentitan/src/prim_subreg_ext.sv \
  $(RI)/vendor/lowrisc_opentitan/src/prim_subreg.sv $(RI)/src/periph_to_reg.sv

SRCS_spi_host := \
  $(OT)/prim/rtl/prim_util_pkg.sv $(OT)/spi_host/rtl/spi_host_reg_pkg.sv \
  $(OT)/spi_host/rtl/spi_host_cmd_pkg.sv $(TC)/src/rtl/tc_clk.sv \
  $(OT)/prim/prim_pulp_platform/prim_flop_en.sv $(OT)/prim/prim_pulp_platform/prim_flop_2sync.sv \
  $(CC)/src/sync.sv $(OT)/prim/rtl/prim_fifo_sync_cnt.sv $(OT)/prim/rtl/prim_fifo_sync.sv \
  $(OT)/prim/rtl/prim_packer_fifo.sv $(OT)/prim/rtl/prim_intr_hw.sv $(REG) $(RI)/src/reg_demux.sv \
  $(addprefix $(OT)/spi_host/rtl/spi_host_, reg_top.sv byte_merge.sv byte_select.sv \
    command_queue.sv fsm.sv window.sv data_fifos.sv shift_register.sv core.sv) \
  $(OT)/spi_host/rtl/spi_host.sv rtl/spi_host_periph.sv
SRCS_i2c := \
  $(OT)/prim/rtl/prim_util_pkg.sv $(OT)/i2c/rtl/i2c_reg_pkg.sv $(OT)/i2c/rtl/i2c_pkg.sv \
  $(CC)/src/sync.sv $(OT)/prim/prim_pulp_platform/prim_flop_2sync.sv \
  $(OT)/prim/rtl/prim_fifo_sync_cnt.sv $(OT)/prim/rtl/prim_fifo_sync.sv \
  $(OT)/prim/rtl/prim_intr_hw.sv $(REG) \
  $(addprefix $(OT)/i2c/rtl/i2c_, reg_top.sv fsm.sv core.sv) $(OT)/i2c/rtl/i2c.sv \
  rtl/i2c_periph.sv

# Packages with the FIFO depths set
PKGS := spi_host/src/spi_host_reg_pkg.sv i2c/src/i2c_reg_pkg.sv

LICENSE := // Copyright 2026 ETH Zurich and University of Bologna.\n// Licensed under the \
  Apache License, Version 2.0, see LICENSE for details.\n// SPDX-License-Identifier: Apache-2.0\n//

all: $(addprefix $(BUILD)/,$(addsuffix /done,$(IPS)))
	rm -rf $(GEN) && mkdir -p $(GEN)
	@# the '// command:' header holds absolute paths: dropped
	@for f in $(addsuffix /out/*.sv,$(addprefix $(BUILD)/,$(IPS))); do \
	  g=$(GEN)/$$(basename $$f); \
	  { printf '$(LICENSE)\n'; grep -v '^// command:' $$f; } > $$g.new; \
	  if [ -e $$g ]; then cmp -s $$g.new $$g || { echo "error: $$g differs between IPs"; exit 1; }; \
	    rm $$g.new; else mv $$g.new $$g; fi; done
	cp $(addprefix $(BUILD)/,$(PKGS)) $(GEN)/

.SECONDEXPANSION:
$(BUILD)/%/done: tmr.cfg $$(SRCS_$$*)
	rm -rf $(BUILD)/$* && mkdir -p $(BUILD)/$*/src
	cp $(SRCS_$*) $(BUILD)/$*/src/
	@# i2c does not pass FifoDepth down: the i2c_core default is set as well
	cd $(BUILD)/$*/src && sed -i \
	  -e 's/parameter int TxDepth = [0-9]*;/parameter int TxDepth = $(SPI_TX_DEPTH);/' \
	  -e 's/parameter int RxDepth = [0-9]*;/parameter int RxDepth = $(SPI_RX_DEPTH);/' \
	  -e 's/parameter int FifoDepth = [0-9]*;/parameter int FifoDepth = $(I2C_FIFO_DEPTH);/' \
	  -e 's/\(parameter int  *FifoDepth = \)[0-9]*$$/\1$(I2C_FIFO_DEPTH)/' \
	  $(notdir $(SRCS_$*))
	cd $(BUILD)/$*/src && $(TMRG_SV) -I $(CC)/include -I $(RI)/include -D SYNTHESIS \
	  --top-module $*_periph --vote-registers --common-cells-postfix _ot -c $(CURDIR)/tmr.cfg \
	  --tmr-dir ../out $(notdir $(SRCS_$*)) | grep -v '^Wrote '
	touch $@

clean:
	rm -rf $(BUILD)

.PHONY: all clean

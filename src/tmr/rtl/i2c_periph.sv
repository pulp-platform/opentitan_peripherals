// Copyright 2026 ETH Zurich and University of Bologna.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0
//
// I2C behind a flat peripheral bus port, the tmrg-sv source of i2c_periphTMR.

`include "register_interface/typedef.svh"

module i2c_periph #(
  parameter int unsigned IdWidth = 1
) (
  input  logic               clk_i,
  input  logic               rst_ni,
  input  logic               req_i,
  output logic               gnt_o,
  input  logic [31:0]        addr_i,
  input  logic               we_i,
  input  logic [3:0]         be_i,
  input  logic [31:0]        wdata_i,
  input  logic [IdWidth-1:0] id_i,
  output logic               rvalid_o,
  output logic [31:0]        rdata_o,
  output logic               err_o,
  output logic [IdWidth-1:0] rid_o,
  input  logic               cio_scl_i,
  output logic               cio_scl_o,
  output logic               cio_scl_en_o,
  input  logic               cio_sda_i,
  output logic               cio_sda_o,
  output logic               cio_sda_en_o,
  output logic               intr_fmt_threshold_o,
  output logic               intr_rx_threshold_o,
  output logic               intr_fmt_overflow_o,
  output logic               intr_rx_overflow_o,
  output logic               intr_nak_o,
  output logic               intr_scl_interference_o,
  output logic               intr_sda_interference_o,
  output logic               intr_stretch_timeout_o,
  output logic               intr_sda_unstable_o,
  output logic               intr_cmd_complete_o,
  output logic               intr_tx_stretch_o,
  output logic               intr_tx_overflow_o,
  output logic               intr_acq_full_o,
  output logic               intr_unexp_stop_o,
  output logic               intr_host_timeout_o
);

  // Pads stay single: outputs are voted, inputs fanned out.
  // tmrg shared clk_i rst_ni
  // tmrg do_not_triplicate cio_scl_i
  // tmrg do_not_triplicate cio_scl_o
  // tmrg do_not_triplicate cio_scl_en_o
  // tmrg do_not_triplicate cio_sda_i
  // tmrg do_not_triplicate cio_sda_o
  // tmrg do_not_triplicate cio_sda_en_o

  `REG_BUS_TYPEDEF_ALL(reg, logic [31:0], logic [31:0], logic [3:0])

  reg_req_t reg_req;
  reg_rsp_t reg_rsp;

  periph_to_reg #(
    .AW    ( 32        ),
    .DW    ( 32        ),
    .BW    ( 8         ),
    .IW    ( IdWidth   ),
    .req_t ( reg_req_t ),
    .rsp_t ( reg_rsp_t )
  ) i_periph_to_reg (
    .clk_i,
    .rst_ni,
    .req_i,
    .add_i     ( addr_i   ),
    .wen_i     ( ~we_i    ),
    .wdata_i,
    .be_i,
    .id_i,
    .gnt_o,
    .r_rdata_o ( rdata_o  ),
    .r_opc_o   ( err_o    ),
    .r_id_o    ( rid_o    ),
    .r_valid_o ( rvalid_o ),
    .reg_req_o ( reg_req  ),
    .reg_rsp_i ( reg_rsp  )
  );

  i2c #(
    .reg_req_t ( reg_req_t ),
    .reg_rsp_t ( reg_rsp_t )
  ) i_i2c (
    .clk_i,
    .rst_ni,
    .reg_req_i ( reg_req ),
    .reg_rsp_o ( reg_rsp ),
    .cio_scl_i,
    .cio_scl_o,
    .cio_scl_en_o,
    .cio_sda_i,
    .cio_sda_o,
    .cio_sda_en_o,
    .intr_fmt_threshold_o,
    .intr_rx_threshold_o,
    .intr_fmt_overflow_o,
    .intr_rx_overflow_o,
    .intr_nak_o,
    .intr_scl_interference_o,
    .intr_sda_interference_o,
    .intr_stretch_timeout_o,
    .intr_sda_unstable_o,
    .intr_cmd_complete_o,
    .intr_tx_stretch_o,
    .intr_tx_overflow_o,
    .intr_acq_full_o,
    .intr_unexp_stop_o,
    .intr_host_timeout_o
  );

endmodule

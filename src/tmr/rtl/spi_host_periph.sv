// Copyright 2026 ETH Zurich and University of Bologna.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0
//
// SPI host behind a flat peripheral bus port, the tmrg-sv source of spi_host_periphTMR.

`include "register_interface/typedef.svh"

module spi_host_periph #(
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
  output logic               cio_sck_o,
  output logic               cio_sck_en_o,
  output logic [2:0]         cio_csb_o,
  output logic [2:0]         cio_csb_en_o,
  output logic [3:0]         cio_sd_o,
  output logic [3:0]         cio_sd_en_o,
  input  logic [3:0]         cio_sd_i,
  output logic               intr_error_o,
  output logic               intr_spi_event_o
);

  // Pads stay single: outputs are voted, inputs fanned out.
  // tmrg shared clk_i rst_ni
  // tmrg do_not_triplicate cio_sck_o
  // tmrg do_not_triplicate cio_sck_en_o
  // tmrg do_not_triplicate cio_csb_o
  // tmrg do_not_triplicate cio_csb_en_o
  // tmrg do_not_triplicate cio_sd_o
  // tmrg do_not_triplicate cio_sd_en_o
  // tmrg do_not_triplicate cio_sd_i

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

  spi_host #(
    .reg_req_t ( reg_req_t ),
    .reg_rsp_t ( reg_rsp_t )
  ) i_spi_host (
    .clk_i,
    .rst_ni,
    .reg_req_i ( reg_req ),
    .reg_rsp_o ( reg_rsp ),
    .cio_sck_o,
    .cio_sck_en_o,
    .cio_csb_o,
    .cio_csb_en_o,
    .cio_sd_o,
    .cio_sd_en_o,
    .cio_sd_i,
    .intr_error_o,
    .intr_spi_event_o
  );

endmodule

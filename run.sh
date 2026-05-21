#!/usr/bin/env bash
set -euo pipefail

rm -f work-obj*.cf tb_metastability_chain

ghdl -a --std=08 rtl/metastable_dff.vhd
ghdl -a --std=08 tb/tb_metastability_chain.vhd
ghdl -e --std=08 tb_metastability_chain
ghdl -r --std=08 tb_metastability_chain --vcd=metastability_chain.vcd

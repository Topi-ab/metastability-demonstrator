# VHDL Metastability Model

This project contains a parametrizable 1-bit DFF model with setup/hold
violation behavior and a GHDL testbench that chains four instances.

## Run

```sh
docker-compose run --rm sim
```

The run emits `metastability_chain.vcd` and reports the number of observed
metastable output events for each stage.

## DFF Model

`rtl/metastable_dff.vhd` treats `std_logic` values as:

- `'0'`, `'1'`: valid binary states
- `'Z'`: metastable state

Generics:

- `t_setup`: setup time window before the rising clock edge
- `t_hold`: hold time window after the rising clock edge
- `t_co`: clock-to-output delay
- `randomize_ratio`: probability that a violation resolves directly to a
  random binary value after `t_co`
- `metastability_tau`: exponential-distribution time constant for the
  metastable duration
- `seed1_g`, `seed2_g`: random seeds for repeatable simulations

On setup or hold violation, or when `d = 'Z'` is sampled at the active edge,
the DFF either resolves randomly to `'0'`/`'1'` after `t_co`, or drives `'Z'`
after `t_co` and later resolves to a random binary value. The metastable
duration follows:

```text
duration = -ln(U) * metastability_tau
```

where `U` is uniformly distributed in `(0, 1]`.

## Testbench

`tb/tb_metastability_chain.vhd` drives an asynchronous input into a 4-stage
chain and keeps one 32-bit unsigned metastability-event counter per stage. A
typical run reports a steep reduction across the chain, for example:

```text
metastable events q0=3066 q1=885 q2=222 q3=52
```

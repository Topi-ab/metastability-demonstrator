library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_metastability_chain is
end entity tb_metastability_chain;

architecture sim of tb_metastability_chain is
  constant clk_period : time := 10 ns;
  constant sim_cycles : natural := 5000;

  signal clk     : std_logic := '0';
  signal async_d : std_logic := '0';
  signal q0      : std_logic := '0';
  signal q1      : std_logic := '0';
  signal q2      : std_logic := '0';
  signal q3      : std_logic := '0';

  signal meta_count0 : unsigned(31 downto 0) := (others => '0');
  signal meta_count1 : unsigned(31 downto 0) := (others => '0');
  signal meta_count2 : unsigned(31 downto 0) := (others => '0');
  signal meta_count3 : unsigned(31 downto 0) := (others => '0');

  procedure count_metastable (
    signal q : in std_logic;
    signal c : inout unsigned(31 downto 0)
  ) is
  begin
    if q'event and q = 'Z' then
      c <= c + 1;
    end if;
  end procedure;
begin
  clk <= not clk after clk_period / 2;

  first_stage : entity work.metastable_dff
    generic map (
      t_setup           => 1 ns,
      t_hold            => 1 ns,
      t_co              => 1 ns,
      randomize_ratio   => 0.25,
      metastability_tau => 7 ns,
      seed1_g           => 11,
      seed2_g           => 13
    )
    port map (
      clk => clk,
      d   => async_d,
      q   => q0
    );

  second_stage : entity work.metastable_dff
    generic map (
      t_setup           => 1 ns,
      t_hold            => 1 ns,
      t_co              => 1 ns,
      randomize_ratio   => 0.25,
      metastability_tau => 7 ns,
      seed1_g           => 23,
      seed2_g           => 29
    )
    port map (
      clk => clk,
      d   => q0,
      q   => q1
    );

  third_stage : entity work.metastable_dff
    generic map (
      t_setup           => 1 ns,
      t_hold            => 1 ns,
      t_co              => 1 ns,
      randomize_ratio   => 0.25,
      metastability_tau => 7 ns,
      seed1_g           => 31,
      seed2_g           => 37
    )
    port map (
      clk => clk,
      d   => q1,
      q   => q2
    );

  fourth_stage : entity work.metastable_dff
    generic map (
      t_setup           => 1 ns,
      t_hold            => 1 ns,
      t_co              => 1 ns,
      randomize_ratio   => 0.25,
      metastability_tau => 7 ns,
      seed1_g           => 41,
      seed2_g           => 43
    )
    port map (
      clk => clk,
      d   => q2,
      q   => q3
    );

  stimulus : process
  begin
    for i in 0 to sim_cycles - 1 loop
      wait until rising_edge(clk);
      wait for 500 ps;
      async_d <= not async_d;
    end loop;

    wait for 20 * clk_period;

    report "metastable events q0=" & integer'image(to_integer(meta_count0))
      & " q1=" & integer'image(to_integer(meta_count1))
      & " q2=" & integer'image(to_integer(meta_count2))
      & " q3=" & integer'image(to_integer(meta_count3));

    assert meta_count0 > meta_count1
      report "expected stage 0 to see more metastability than stage 1"
      severity failure;
    assert meta_count1 >= meta_count2
      report "expected stage 1 to see at least as much metastability as stage 2"
      severity failure;
    assert meta_count2 >= meta_count3
      report "expected stage 2 to see at least as much metastability as stage 3"
      severity failure;

    report "4-stage chain reduced observed metastability";
    std.env.stop;
  end process stimulus;

  count_metastable(q0, meta_count0);
  count_metastable(q1, meta_count1);
  count_metastable(q2, meta_count2);
  count_metastable(q3, meta_count3);
end architecture sim;

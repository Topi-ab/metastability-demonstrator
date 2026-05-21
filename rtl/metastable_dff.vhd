library ieee;
use ieee.std_logic_1164.all;
use ieee.math_real.all;

entity metastable_dff is
  generic (
    t_setup              : time := 1 ns;
    t_hold               : time := 1 ns;
    t_co                 : time := 1 ns;
    randomize_ratio      : real := 0.50;
    metastability_tau    : time := 10 ns;
    seed1_g              : positive := 1;
    seed2_g              : positive := 2
  );
  port (
    clk : in  std_logic;
    d   : in  std_logic;
    q   : out std_logic := '0'
  );
end entity metastable_dff;

architecture behavioral of metastable_dff is
  procedure violation_response (
    variable seed1 : inout positive;
    variable seed2 : inout positive;
    signal   s     : out std_logic;
    constant delay : in time
  ) is
    variable r        : real;
    variable u        : real;
    variable duration : time;
  begin
    uniform(seed1, seed2, r);

    if r < randomize_ratio then
      uniform(seed1, seed2, r);
      if r < 0.5 then
        s <= '0' after delay;
      else
        s <= '1' after delay;
      end if;
    else
      uniform(seed1, seed2, u);
      if u < 1.0E-12 then
        u := 1.0E-12;
      end if;

      duration := integer(-log(u) * real(metastability_tau / 1 ps)) * 1 ps;
      if duration < 1 ps then
        duration := 1 ps;
      end if;

      uniform(seed1, seed2, r);
      if r < 0.5 then
        s <= transport 'Z' after delay, '0' after delay + duration;
      else
        s <= transport 'Z' after delay, '1' after delay + duration;
      end if;
    end if;
  end procedure;
begin
  model_proc : process (clk, d)
    variable seed1 : positive := seed1_g + 101;
    variable seed2 : positive := seed2_g + 103;
    variable clk_sample_time : time := -1 sec;
    variable edge_seen : boolean := false;
    variable delay_to_tco : time;
  begin
    if rising_edge(clk) then
      clk_sample_time := now;
      edge_seen := true;

      if (d = 'Z') or (d'last_event < t_setup) then
        violation_response(seed1, seed2, q, t_co);
      elsif d = '0' or d = '1' then
        q <= d after t_co;
      else
        violation_response(seed1, seed2, q, t_co);
      end if;
    elsif d'event then
      if edge_seen and now > clk_sample_time and now - clk_sample_time < t_hold then
        if now - clk_sample_time < t_co then
          delay_to_tco := t_co - (now - clk_sample_time);
        else
          delay_to_tco := 0 ps;
        end if;

        violation_response(seed1, seed2, q, delay_to_tco);
      end if;
    end if;
  end process model_proc;
end architecture behavioral;

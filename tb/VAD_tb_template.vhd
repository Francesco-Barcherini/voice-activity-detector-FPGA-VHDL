library ieee;
  use ieee.std_logic_1164.all;
  use ieee.std_logic_unsigned.all;
  use IEEE.numeric_std.all;

entity VAD_tb is
end VAD_tb;

architecture testbench of VAD_tb is
  component VAD is
    generic (
      Nbit : natural := 16
    );

    port (
      x : in std_logic_vector(Nbit-1 downto 0);
      frame_start: in std_logic;
      clk: in std_logic;
      a_rst_n: in std_logic;
      vad: out std_logic
    );
  end component;

  constant T_clk : time := 62.5 us; -- 16 KHz clock

  signal x: std_logic_vector(15 downto 0);
  signal frame_start: std_logic;
  signal clk: std_logic := '0';
  signal a_rst_n: std_logic;  -- reset signal for the VAD
  signal a_rst_n_tb: std_logic; -- reset signal for the testbench
  signal vad_out: std_logic;

  signal running: std_logic := '1';
  
  signal expected_output : std_logic := '0';
  signal wrong_output : std_logic := '0';

  constant T_RESET : time := 100 us;
  
  -- signal arr_x : std_logic_aoa (0 to 127)( 31 downto 0);

begin
--  clk <= (not clk) after T_clk / 2 when running = '1' else '0';
  clk <= (not(clk) and running) after T_clk / 2;
  a_rst_n_tb <= '1' after T_RESET;

  DUT : VAD
    generic map (
      Nbit => 16
    )
    port map (
      clk => clk,
      a_rst_n => a_rst_n,
      x => x,
      frame_start => frame_start,
      vad => vad_out
    );
    
  wrong_output <= vad_out xor expected_output;

-- GENERATE reset
-- GENERATE wait
-- GENERATE over val
-- GENERATE under val
-- GENERATE overflow
-- GENERATE silence
-- GENERATE over off by one starting
-- GENERATE under off by one starting
-- GENERATE over off by one ending
-- GENERATE under off by one ending
-- GENERATE random
-- GENERATE wait
-- GENERATE over val
-- GENERATE wait
-- GENERATE under val
-- GENERATE wait
-- GENERATE overflow
-- GENERATE wait
-- GENERATE silence
-- GENERATE wait
-- GENERATE over off by one starting
-- GENERATE wait
-- GENERATE under off by one starting
-- GENERATE wait
-- GENERATE over off by one ending
-- GENERATE wait
-- GENERATE under off by one ending
-- GENERATE wait
-- GENERATE random
-- GENERATE wait
-- GENERATE random
-- GENERATE wait
-- GENERATE random
-- GENERATE wait
-- GENERATE reset
-- GENERATE random
-- GENERATE wait
-- GENERATE reset-middle
-- GENERATE random
-- GENERATE wait
-- GENERATE signals

end architecture;


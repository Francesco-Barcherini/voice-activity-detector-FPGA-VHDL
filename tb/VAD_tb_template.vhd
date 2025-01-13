library ieee;
  use ieee.std_logic_1164.all;
  use ieee.std_logic_unsigned.all;
  use IEEE.numeric_std.all;

entity VAD_tb is
end VAD_tb;

architecture testbench of VAD_tb is
  -- DUT component
  component VAD is
    generic (
      Nbit : natural := 16
    );

    port (
      clk: in std_logic;
      rst_n: in std_logic;
      x : in std_logic_vector(Nbit-1 downto 0);
      frame_start: in std_logic;
      vad: out std_logic
    );
  end component;

  -- 16 kHz sampling rate
  constant T_clk : time := 62.5 us;

  -- DUT inputs
  signal x: std_logic_vector(15 downto 0);
  signal frame_start: std_logic;
  signal clk: std_logic := '0';
  signal rst_n: std_logic;

  -- DUT outputs
  signal vad_out: std_logic;

  -- Testbench signals
  signal running: std_logic := '1';
  
  signal expected_output : std_logic := '0';
  signal wrong_output : std_logic := '0';

begin
  -- Generate clock signal
  clk <= (not(clk) and running) after T_clk / 2;

  -- Connect DUT
  DUT : VAD
    generic map (
      Nbit => 16
    )
    port map (
      clk => clk,
      rst_n => rst_n,
      x => x,
      frame_start => frame_start,
      vad => vad_out
    );
    
  -- Compare output with expected output to visualize errors
  wrong_output <= vad_out xor expected_output;

-- GENERATE reset start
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
-- GENERATE over off by one ending
-- GENERATE start -200
-- GENERATE start -100
-- GENERATE wait
-- GENERATE under off by one starting
-- GENERATE start -255
-- GENERATE start -254
-- GENERATE start -250
-- GENERATE wait
-- GENERATE random
-- GENERATE random
-- GENERATE random
-- GENERATE random
-- GENERATE start press -1024
-- GENERATE wait
-- GENERATE reset
-- GENERATE wait long
-- GENERATE random
-- GENERATE wait
-- GENERATE reset middle
-- GENERATE random
-- GENERATE wait
-- GENERATE signals

end architecture;


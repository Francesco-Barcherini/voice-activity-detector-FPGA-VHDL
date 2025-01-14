library ieee;
  use ieee.std_logic_1164.all;
  use ieee.std_logic_unsigned.all;
  use IEEE.numeric_std.all;

entity VAD_tb_audio_sample is
end VAD_tb_audio_sample;

architecture testbench of VAD_tb_audio_sample is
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
-- GENERATE wave tb/audio_sample.wav
-- GENERATE wait
-- GENERATE signals

end architecture;


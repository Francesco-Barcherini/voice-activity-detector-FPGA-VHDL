library ieee;
  use ieee.std_logic_1164.all;
  use ieee.std_logic_unsigned.all;
  use IEEE.numeric_std.all;

entity VAD is
  generic (
    Nbit : natural := 16
  );

  port (
    clk, a_rst_n: in std_logic;
    x: in std_logic_vector(Nbit-1 downto 0);
    frame_start: in std_logic;
    vad: out std_logic
  );
end entity;

architecture rtl of VAD is
  signal abs_out : std_logic_vector(Nbit-1 downto 0);
  signal square_out : std_logic_vector(2*Nbit-1 downto 0);
  signal sum_in : std_logic_vector(Nbit+8-1 downto 0);
  signal sum_out : std_logic_vector(Nbit+8-1 downto 0);
  signal multiplexer_out : std_logic_vector(Nbit+8-1 downto 0);
  signal accumulator_out : std_logic_vector(Nbit+8-1 downto 0);
  signal comparator_out : std_logic;
  signal d_reg : std_logic_vector(0 downto 0);
  signal vad_vector : std_logic_vector(0 downto 0); -- TODO fare meglio sta porcata
  signal ow_out : std_logic;
  signal state : std_logic;

  signal latch_s : std_logic;
  signal latch_r : std_logic;

  -- threshold for comparator equal to 5*256               12.8 b"000001100110011001100110";
  constant comparator_threshold : std_logic_vector(Nbit+8-1 downto 0) :=  std_logic_vector(to_unsigned(integer(12.8 * 2.0**15), Nbit+8));

  
  -- instantiate components
  component ABS_N is
    generic (N : natural := 16);
    port (
      x   : in std_logic_vector(N-1 downto 0);
      y   : out std_logic_vector(N-1 downto 0)
    );
  end component;
  
  component DFF_N is
    generic (N : natural := 8);
    port (
      clk, a_rst_n : in std_logic;
      d : in std_logic_vector (N-1 downto 0);
      q : out std_logic_vector (N-1 downto 0)
    );
  end component;
  
  component COUNTER_N is
    generic (N : natural := 8);
    port (
      clk, a_rst_n : in std_logic;
      counting : in std_logic;
      ow : out std_logic
    );
  end component;
  
  component SR_LATCH is
    port (
      S, R: in std_logic;
      Q, Qn: out std_logic
    );
  end component;

begin
  ABS_block : ABS_N
    generic map (N => Nbit)
    port map (
      x => x,
      y => abs_out
    );
    
  square_out <= abs_out * abs_out;
  sum_in <= b"00000000" & square_out(2*Nbit-2 downto Nbit-1);
  sum_out <= std_logic_vector(unsigned(sum_in) + unsigned(accumulator_out));

  multiplexer_out <= sum_out when frame_start = '0' else sum_in;

  ACCUMULATOR : DFF_N
    generic map (N => Nbit+8)
    port map (
      clk => clk,
      a_rst_n => a_rst_n,
      d => multiplexer_out,
      q => accumulator_out
    );
    
  comparator_out <= '1' when accumulator_out >= comparator_threshold else '0';

  -- Combinatorial network for SR latch control
  latch_s <= frame_start and a_rst_n;
  latch_r <= (ow_out and not frame_start) or not a_rst_n;

  STATE_LATCH : SR_LATCH
    port map (
      S => latch_s,
      R => latch_r,
      Q => state,
      Qn => open
    );

    COUNTER : COUNTER_N
    generic map (N => 8)
    port map (
      clk => clk,
      a_rst_n => a_rst_n,
      counting => state,
      ow => ow_out
    );

  d_reg(0) <= comparator_out when ow_out = '1' else vad_vector(0);
  
  OUT_REG : DFF_N
    generic map (N => 1)
    port map (
      clk => clk,
      a_rst_n => a_rst_n,
      d => d_reg,
      q => vad_vector
    );
  
  vad <= vad_vector(0);

end architecture;
  

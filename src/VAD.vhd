library ieee;
  use ieee.std_logic_1164.all;

entity VAD is
  generic (
    N : natural := 16
  );

  port (
    x : in std_logic_vector(N-1 downto 0);
    frame_start: in std_logic;
    clk: in std_logic;
    rst_n: in std_logic;
    vad: out std_logic
  );
end entity;

architecture rtl of VAD is
  signal abs_out : std_logic_vector(N-1 downto 0);
  signal square_out : std_logic_vector(N-1 downto 0);
  signal sum_out : std_logic_vector(N-1 downto 0);
  signal multiplexer_out : std_logic_vector(N-1 downto 0);
  signal accumulator_out : std_logic_vector(N-1 downto 0);
  signal comparator_out : std_logic_vector(0 downto 0);
  signal vad_vector : std_logic_vector(0 downto 0); -- TODO fare meglio sta porcata
  signal ow_out : std_logic;
  signal state : std_logic;
  signal state_n : std_logic;

  signal counter_rst : std_logic;
  signal srff_r : std_logic;

  -- threshold for comparator equal to 5*256 TODO: change to 5*256
  constant comparator_threshold : std_logic_vector(N-1 downto 0) :=  x"0001";

  
  -- instantiate components
  component abs_N is
    generic (N : natural := 16);
    port (
      x   : in std_logic_vector(N-1 downto 0);
      y   : out std_logic_vector(N-1 downto 0)
    );
  end component;
  
  component square_N is
    generic (N : positive := 16);
    port (
      x   : in std_logic_vector(N-1 downto 0);
      y   : out std_logic_vector(N-1 downto 0)
    );
  end component;
  
  component adder_N is
    generic (N : natural := 16);
    port (
      a, b : in  std_logic_vector(N-1 downto 0);
      sum  : out std_logic_vector(N-1 downto 0)
    );
  end component;
  
  component DFF_N is
    generic (N : natural := 8);
    port (
      clk, rst, en : in std_logic;
      d : in std_logic_vector (N-1 downto 0);
      q : out std_logic_vector (N-1 downto 0)
    );
  end component;
  
  component counter_N is
    generic (N : natural := 8);
    port (
      clk, rst : in std_logic;
      -- cnt : out std_logic_vector(N-1 downto 0);
      ow : out std_logic
    );
  end component;
  
  component multiplexer_2 is
    generic (N : natural := 16);
    port (
      in1, in2 : in  std_logic_vector(N-1 downto 0);
      sel      : in  std_logic;
      y      : out std_logic_vector(N-1 downto 0)
    );
  end component;
  
  component comparator_N is
    generic (N : integer := 16);
    port (
      a, b : in  std_logic_vector(N-1 downto 0);
      y    : out std_logic
    );
  end component;
  
  component SRFF is
    port (
      S, R, clk: in std_logic;
      Q, Qn: out std_logic
    );
  end component;
begin
  ABS_block : abs_N
    generic map (N => N)
    port map (
      x => x,
      y => abs_out
    );

  SQUARE : square_N
    generic map (N => N)
    port map (
      x => abs_out,
      y => square_out
    );

  ADDER : adder_N
    generic map (N => N)
    port map (
      a => square_out,
      b => accumulator_out,
      sum => sum_out
    );

  MULTIPLEXER : multiplexer_2
    generic map (N => N)
    port map (
      in1 => sum_out,
      in2 => square_out,
      sel => frame_start,
      y => multiplexer_out
    );

  ACCUMULATOR : DFF_N
    generic map (N => N)
    port map (
      clk => clk,
      rst => rst_n,
      en => '1',
      d => multiplexer_out,
      q => accumulator_out
    );

  COMPARATOR : comparator_N
    generic map (N => N)
    port map (
      a => accumulator_out,
      b => comparator_threshold,
      y => comparator_out(0)
    );

  OUT_REG : DFF_N
    generic map (N => 1)
    port map (
      clk => clk,
      rst => rst_n,
      en => ow_out,
      d => comparator_out,
      q => vad_vector
    );

  COUNTER : counter_N
    generic map (N => 8)
    port map (
      clk => clk,
      rst => counter_rst,
      ow => ow_out
    );

  STATE_FF : SRFF
    port map (
      S => frame_start,
      R => srff_r,
      clk => clk,
      Q => state,
      Qn => state_n
    );

  vad <= vad_vector(0);
  counter_rst <= frame_start or state_n or not rst_n;
  srff_r <= ow_out and not frame_start;

end architecture;
  

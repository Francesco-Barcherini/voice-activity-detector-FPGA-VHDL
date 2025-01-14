library ieee;
  use ieee.std_logic_1164.all;
  use ieee.std_logic_unsigned.all;
  use IEEE.numeric_std.all;

-- VAD: Voice Activity Detector implementation
entity VAD is
  generic (
    Nbit : natural := 16 -- number of bits for input signal
  );

  port (
    -- clock and asynchronous reset
    clk, rst_n: in std_logic;
    -- x[n] samples of the input signal in C2 representation
    -- LSB = 2^-15 => [-2^15, 2^15-1] * LSB = [-1, 1-2^-15]
    x: in std_logic_vector(Nbit-1 downto 0);
    -- frame_start signal to indicate the start of a new frame
    frame_start: in std_logic;
    -- vad output signal: '1' if voice activity detected, '0' otherwise
    vad: out std_logic
  );
end entity;

architecture rtl of VAD is
  ----------------------
  --    components    --
  ----------------------

  -- absolute value of input signal
  component ABS_N is
    generic (N : natural := 16);
    port (
      x   : in std_logic_vector(N-1 downto 0);
      y   : out std_logic_vector(N-1 downto 0)
    );
  end component;
  
  -- positive edge-triggered D flip-flop with N bits
  component DFF_N is
    generic (N : natural := 8);
    port (
      clk, a_rst_n : in std_logic;
      d : in std_logic_vector (N-1 downto 0);
      q : out std_logic_vector (N-1 downto 0)
    );
  end component;
  
  -- positive edge-triggered D flip-flop with 1 bit
  component DFF_1 is
    port (
      clk, a_rst_n : in std_logic;
      d : in std_logic;
      q : out std_logic
    );
  end component;
  
  -- counter with N bits and output ow when counter reaches 2^N-1
  component COUNTER_N is
    generic (N : natural := 8);
    port (
      clk, a_rst_n : in std_logic;
      counting : in std_logic;
      ow : out std_logic
    );
  end component;

  ---------------------------  
  -- signals and constants --
  ---------------------------

  -- register q for input signals
  signal x_reg : std_logic_vector(Nbit-1 downto 0); -- x[n]
  signal frame_start_reg : std_logic; -- frame_start

  -- absolute value of input signal
  -- b.bbbbbbbbbbbbbbb unsigned fixed-point in [0, 1], LSB = 2^-15
  signal abs_out : std_logic_vector(Nbit-1 downto 0); 

  -- square of absolute value of input signal (2*Nbits)
  -- bB.BBBBBBBBBBBBBBBbbbbbbbbbbbbbbb
  -- the value is <= 1 and discard last bits
  signal square_out : std_logic_vector(2*Nbit-1 downto 0); 

  -- the value in accumulator is the sum of 256 squares <= 1
  -- so we need 8 bits for overflow: bbbbbbbbb.bbbbbbbbbbbbbbb
  signal sum_in : std_logic_vector(Nbit+8-1 downto 0); -- input of sum_24
  signal sum_out : std_logic_vector(Nbit+8-1 downto 0); -- output of sum_24
  -- multiplexer output (sum_in or sum_out according to frame_start)
  signal multiplexer_out : std_logic_vector(Nbit+8-1 downto 0); 
  -- accumulator register output
  signal accumulator_out : std_logic_vector(Nbit+8-1 downto 0); 

  -- control signal for counter
  -- combinatorial network for state DFF
  signal latch_state : std_logic; 
  -- state DFF output (1 if receiving samples, 0 if waiting for frame_start)
  signal state : std_logic; 
  -- counter enabler
  signal count_enabler : std_logic; 
  -- output of counter (end of frame)
  signal ow_out : std_logic; 

  -- comparator output (accumulator >= threshold)
  signal comparator_out : std_logic; 
  -- d of VAD output register
  signal d_reg : std_logic; 
  -- VAD output
  signal vad_out : std_logic; 

  -- threshold for comparator equal to 0.05*256=12.8 
  -- 24bit: b"000001100.110011001100110";
  constant comparator_threshold : std_logic_vector(Nbit+8-1 downto 0) :=  std_logic_vector(to_unsigned(integer(12.8 * 2.0**15), Nbit+8));

begin
  -- register for input samples x[n]
  X_DREG : DFF_N
    generic map (N => Nbit)
    port map (
      clk => clk,
      a_rst_n => rst_n,
      d => x,
      q => x_reg
    );
  
  -- register for frame_start signal
  FRAME_START_DREG : DFF_1
    port map (
      clk => clk,
      a_rst_n => rst_n,
      d => frame_start,
      q => frame_start_reg
    );
  
  -- to compute the square of the input frame 
  -- we first compute the absolute value
  -- converting from C2 to unsigned representation
  -- LSB = 2^-15
  -- [-2^15, 2^15-1]*LSB -> [0, 2^16-1]*LSB
  -- [-1, 1) -> [0, 1]
  -- absolute value of input signal
  ABS_block : ABS_N
    generic map (N => Nbit)
    port map (
      x => x_reg,
      y => abs_out
    );
  
  -- the square is on 2*Nbit bits, LSB = 2^-30
  square_out <= abs_out * abs_out;
  -- sum of 256 squares <= 1
  -- I represent each addend on Nbit+8 bits to avoid overflow
  -- from the square I discard the last bits and the first bit 2^31*LSB = 2^1 > 1
  sum_in <= b"00000000" & square_out(2*Nbit-2 downto Nbit-1);
  -- the accumulator takes the sum of the sample squared plus itself
  sum_out <= std_logic_vector(unsigned(sum_in) + unsigned(accumulator_out));
  -- frame_start = '0': accumulation continues -> sum_out
  -- frame_start = '1': new frame, the accumulator takes the first sample squared -> sum_in
  multiplexer_out <= sum_in when (((not state) or ow_out) and frame_start_reg) = '1' else sum_out;

  -- accumulator register for the sum of squares of the input signal
  -- on Nbit+8 bits to avoid overflow (sum of 256 elements)
  -- the addend is bbbbbbbbb.bbbbbbbbbbbbbbb, LSB = 2^-15
  ACCUMULATOR : DFF_N
    generic map (N => Nbit+8)
    port map (
      clk => clk,
      a_rst_n => rst_n,
      d => multiplexer_out,
      q => accumulator_out
    );
  
  -- the comparator checks if the accumulator is greater than the threshold
  comparator_out <= '1' when accumulator_out >= comparator_threshold else '0';

  -- the system outputs the new VAD at the end of the frame
  -- when frame_start arrives, the counter starts counting from 0 to 255
  -- when the counter reaches 255, ow is '1', VAD takes the updated value from the comparator and the counter is reset
  -- the counter counts only if the state is '1' (receiving samples)

  -- Combinatorial network for State DFF control
  -- frame_start = '1' -> state <= '1' (new frame)
  -- frame_start = '0':
  --  - ow = '1' -> state <= '0' (end of frame, no new frame)
  --  - ow = '0' -> state <= state (no change)
  latch_state <= frame_start_reg or ((not ow_out) and state);

  -- State DFF
  STATE_DREG : DFF_1
    port map (
      clk => clk,
      a_rst_n => rst_n,
      d => latch_state,
      q => state
    );

  -- counter enabler
  -- the state updates with one clock cycle delay w.r.t. accumulator
  -- at the first sample, accumulator is updated and the counter must be at 1
  -- the counter must count from the first frame_start
  count_enabler <= state or frame_start_reg;

  -- counter with N bits and output ow when counter reaches 2^N-1
  -- ow = '1' at the end of the frame
  COUNTER : COUNTER_N
  generic map (N => 8)
  port map (
    clk => clk,
    a_rst_n => rst_n,
    counting => count_enabler,
    ow => ow_out
  );

  -- the VAD output is updated at the end of the frame
  d_reg <= comparator_out when ow_out = '1' else vad_out;
  
  -- DFF for VAD output
  OUT_DREG : DFF_1
    port map (
      clk => clk,
      a_rst_n => rst_n,
      d => d_reg,
      q => vad_out
    );
    
    -- connect the output
    vad <= vad_out;

end architecture;
  

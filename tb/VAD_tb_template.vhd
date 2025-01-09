library ieee;
  use ieee.std_logic_1164.all;

entity VAD_tb_template is
end VAD_tb_template;

architecture testbench of VAD_tb_template is
  component VAD is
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
  end component;

  constant T_clk : time := 62.5 us; -- 16 KHz clock

  signal x: std_logic_vector(15 downto 0);
  signal frame_start: std_logic;
  signal clk: std_logic := '0';
  signal rst_n: std_logic;
  signal vad_out: std_logic;

  signal running: std_logic := '1';

begin
--  clk <= (not clk) after T_clk / 2 when running = '1' else '0';
  clk <= (not(clk) and running) after T_clk / 2;
  DUT : VAD
    generic map (
      N => 16
    )
    port map (
      x => x,
      frame_start => frame_start,
      clk => clk,
      rst_n => rst_n,
      vad => vad_out
    );

  process (clk)
    variable count: integer := 0;
  begin
    if rising_edge(clk) and count < 260 then
      if count = 0 then
        frame_start <= '1';
      else
        frame_start <= '0';
      end if;
      
      x <= x"0fff";
      count := count + 1;
    end if;

    if count = 260 then
      running <= '0';
    end if;
  end process;

end architecture;


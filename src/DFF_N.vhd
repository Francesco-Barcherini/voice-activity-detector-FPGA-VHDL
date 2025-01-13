library ieee;
  use ieee.std_logic_1164.all;
  
-- DFF_N: positive edge-triggered D flip-flop with N bits
entity DFF_N is
  generic (N : natural := 8);
  port (
    clk, a_rst_n : in std_logic;
    d : in std_logic_vector (N-1 downto 0);
    q : out std_logic_vector (N-1 downto 0)
  );
end entity;

library ieee;
  use ieee.std_logic_1164.all;

-- DFF_1: positive edge-triggered D flip-flop with 1 bit
-- DFF_1 takes std_logic input/output and not std_vector (0 downto 0): code is more clean
entity DFF_1 is
  port (
    clk, a_rst_n : in std_logic;
    d : in std_logic;
    q : out std_logic
  );
end entity;


architecture rtl of DFF_N is
begin
  p_DFF_N : process (clk, a_rst_n)
  begin
    if a_rst_n = '0' then -- active low reset
      q <= (others => '0');
    elsif rising_edge(clk) then -- positive edge-triggered
      q <= d;
    end if;
  end process;
end architecture;


architecture rtl of DFF_1 is
begin
  p_DFF_N : process (clk, a_rst_n)
  begin
    if a_rst_n = '0' then -- active low reset
      q <= '0';
    elsif rising_edge(clk) then -- positive edge-triggered
      q <= d;
    end if;
  end process;
end architecture;

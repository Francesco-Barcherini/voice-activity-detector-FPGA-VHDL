library ieee;
  use ieee.std_logic_1164.all;

entity DFF_N is
  generic (N : natural := 8);
  port (
    clk, a_rst_n : in std_logic;
    d : in std_logic_vector (N-1 downto 0);
    q : out std_logic_vector (N-1 downto 0)
  );
end entity;

architecture rtl of DFF_N is
begin
  p_DFF_N : process (clk, a_rst_n)
  begin
    if a_rst_n = '0' then
      q <= (others => '0');
    elsif rising_edge(clk) then
      q <= d;
    end if;
  end process;
end architecture;

library ieee;
  use ieee.std_logic_1164.all;

entity DFF_N is
  generic (N : natural := 8);
  port (
    clk, rst, en : in std_logic;
    d : in std_logic_vector (N-1 downto 0);
    q : out std_logic_vector (N-1 downto 0)
  );
end entity;

architecture arch of DFF_N is
begin
  p_DFF_N : process (clk)
  begin
    if rising_edge(clk) and  en = '1' then
      if rst = '1' then
        q <= (others => '0');
      else
        q <= d;
      end if;
    end if;
  end process;
end architecture;

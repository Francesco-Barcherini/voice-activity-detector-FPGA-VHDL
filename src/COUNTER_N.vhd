library ieee;
  use ieee.std_logic_1164.all;
  use ieee.std_logic_unsigned.all;

entity COUNTER_N is
  generic (N : natural := 8);
  port (
    clk, rst_n : in std_logic;
    ow : out std_logic
  );
end entity;

architecture arch of COUNTER_N is
  signal cnt : std_logic_vector(N-1 downto 0) := (others => '0');
  constant ones : std_logic_vector(N-1 downto 0) := (others => '1');
begin
  process(clk)
  begin
    if rising_edge(clk) then
      if rst_n = '0' then
        cnt <= (others => '0');
      else
        cnt <= cnt + 1;
      end if;

      if cnt = ones then
        ow <= '1';
      else
        ow <= '0';
      end if;
    end if;
  end process;
end architecture;

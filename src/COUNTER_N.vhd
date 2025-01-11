library ieee;
  use ieee.std_logic_1164.all;
  use ieee.std_logic_unsigned.all;

entity COUNTER_N is
  generic (N : natural := 8);
  port (
    clk, a_rst_n : in std_logic;
    counting : in std_logic;
    ow : out std_logic
  );
end entity;

architecture rtl of COUNTER_N is
  signal cnt : std_logic_vector(N-1 downto 0) := (others => '0');
  constant ones : std_logic_vector(N-1 downto 0) := (others => '1');
begin
  process (clk, a_rst_n)
  begin
    if a_rst_n = '0' then
      cnt <= (others => '0');
      ow <= '0';
    elsif rising_edge(clk) then
      if counting = '1' then
        cnt <= cnt + 1;
      else
        cnt <= (others => '0');
      end if;

      if cnt = ones then
        ow <= '1';
      else
        ow <= '0';
      end if;
    end if;
  end process;
end architecture;

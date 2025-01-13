library ieee;
  use ieee.std_logic_1164.all;
  use ieee.std_logic_unsigned.all;

-- COUNTER_N: counter with N bits and output ow when counter reaches 2^N-1
entity COUNTER_N is
  generic (N : natural := 8);
  port (
    clk, a_rst_n : in std_logic;
    counting : in std_logic; -- counting enabler
    ow : out std_logic -- output '1' when counter reaches 2^N-1
  );
end entity;

architecture rtl of COUNTER_N is
  -- counter from 0 to 2^N-1
  signal cnt : std_logic_vector(N-1 downto 0) := (others => '0');
  -- constant 2^N-1
  constant ones : std_logic_vector(N-1 downto 0) := (others => '1');
begin
  process (clk, a_rst_n)
  begin
    if a_rst_n = '0' then -- active low reset
      cnt <= (others => '0');
      ow <= '0';
    elsif rising_edge(clk) then
      -- counting enabler
      if counting = '1' then
        cnt <= cnt + 1; -- increment counter
      else
        cnt <= (others => '0'); -- reset counter
      end if;

      -- 2^N iterations
      if cnt = ones then
        ow <= '1';
      else
        ow <= '0';
      end if;
    end if;
  end process;
end architecture;

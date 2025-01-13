library ieee;
  use ieee.std_logic_1164.all;
  use ieee.std_logic_unsigned.all;

-- ABS_N: Absolute value of a signed number in C2 representation
entity ABS_N is
  generic (N : natural := 16); -- number of bits
  port (
    -- input (C2 representation)
    x   : in std_logic_vector(N-1 downto 0);
    -- output (absolute value)
    y   : out std_logic_vector(N-1 downto 0)
  );
end entity;

architecture dataflow of ABS_N is
begin
  -- if x(N-1) = '0' x is positive, y = x
  -- if x(N-1) = '1' x is negative, y = (not x) + 1
  y <= x when x(N-1) = '0' else (not x) + 1;
end architecture;


library ieee;
  use ieee.std_logic_1164.all;
  use ieee.std_logic_unsigned.all;

entity ABS_N is
  generic (N : natural := 16);
  port (
    x   : in std_logic_vector(N-1 downto 0);
    y   : out std_logic_vector(N-1 downto 0)
  );
end entity;

architecture dataflow of ABS_N is
begin
  y <= x when x(N-1) = '0' else (not x) + 1;
end architecture;


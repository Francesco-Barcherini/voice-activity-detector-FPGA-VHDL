library ieee;
  use ieee.std_logic_1164.all;
  --use IEEE.numeric_std.all;
  use ieee.std_logic_unsigned.all;

entity square_N is
  generic (N : positive := 16);
  port (
    x   : in std_logic_vector(N-1 downto 0);
    y   : out std_logic_vector(N-1 downto 0)
  );
end entity;

architecture arch of square_N is
  signal square : std_logic_vector(2*N-1 downto 0);
begin
  -- take just the high N bits of the product (from the multiplication)
  square <= x*x;
  y <= square (2*N-1 downto N);
end architecture;



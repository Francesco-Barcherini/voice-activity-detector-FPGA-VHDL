library ieee;
  use ieee.std_logic_1164.all;
  use ieee.std_logic_unsigned.all;
  use IEEE.numeric_std.all;

entity adder_N is
  generic (N : natural := 16);
  port (
    a, b : in  std_logic_vector(N-1 downto 0);
    sum  : out std_logic_vector(N-1 downto 0)
  );
end entity;

architecture arc of adder_N is
begin
  sum <= std_logic_vector(unsigned(a) + unsigned(b));
end architecture;



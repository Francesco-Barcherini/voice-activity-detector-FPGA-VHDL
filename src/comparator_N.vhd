library ieee;
  use ieee.std_logic_1164.all;

entity comparator_N is
  generic (N : integer := 16);
  port (
    a, b : in  std_logic_vector(N-1 downto 0);
    y    : out std_logic
  );
end entity;

architecture arch of comparator_N is
begin
  y <= '1' when a >= b else '0';
end architecture;


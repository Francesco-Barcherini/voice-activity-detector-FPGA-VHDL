library ieee;
  use ieee.std_logic_1164.all;

entity multiplexer_2 is
  generic (N : natural := 16);
  port (
    in1, in2 : in  std_logic_vector(N-1 downto 0);
    sel      : in  std_logic;
    y      : out std_logic_vector(N-1 downto 0)
  );
end entity;

architecture arch of multiplexer_2 is
begin
  process (in1, in2, sel)
  begin
    if sel = '0' then
      y <= in1;
    else
      y <= in2;
    end if;
  end process;
end architecture;


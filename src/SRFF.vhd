library ieee; 
	use ieee.std_logic_1164.all;

entity SRFF is
  port (
    S, R, clk: in std_logic;
    Q, Qn: out std_logic
  );
end entity;

architecture arch of SRFF is
  signal notQ_out : std_logic;
  signal Q_out : std_logic;
  
begin
-- Cercare
  Q_out    <= R nor notQ_out;
  notQ_out <= S nor Q_out;
  Qn <= '0';
  Q <= Q_out;
  Qn <= notQ_out;
end architecture;



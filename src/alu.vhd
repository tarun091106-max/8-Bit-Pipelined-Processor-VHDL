library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu is
  port (
    a, b : in  std_logic_vector(7 downto 0);
    sub  : in  std_logic;                      -- 0 = ADD, 1 = SUB
    y    : out std_logic_vector(7 downto 0);
    zero : out std_logic
  );
end entity;

architecture rtl of alu is
  signal r : unsigned(7 downto 0);
begin
  r    <= unsigned(a) - unsigned(b) when sub = '1' else unsigned(a) + unsigned(b);
  y    <= std_logic_vector(r);
  zero <= '1' when r = 0 else '0';
end architecture;

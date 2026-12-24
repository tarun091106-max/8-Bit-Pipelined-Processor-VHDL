library ieee;
use ieee.std_logic_1164.all;

entity control_unit is
  port (
    op         : in  std_logic_vector(2 downto 0);
    reg_write  : out std_logic;
    mem_to_reg : out std_logic;
    mem_write  : out std_logic;
    alu_sub    : out std_logic
  );
end entity;

architecture rtl of control_unit is
begin
  process (op)
  begin
    reg_write <= '0'; mem_to_reg <= '0'; mem_write <= '0'; alu_sub <= '0';  -- NOP defaults
    case op is
      when "001" => reg_write <= '1';                         -- ADD
      when "010" => reg_write <= '1'; alu_sub <= '1';         -- SUB
      when "011" => reg_write <= '1'; mem_to_reg <= '1';      -- LOAD
      when "100" => mem_write <= '1';                         -- STORE
      when others => null;                                    -- NOP
    end case;
  end process;
end architecture;

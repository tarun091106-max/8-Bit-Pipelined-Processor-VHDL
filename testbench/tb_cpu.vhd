library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_cpu is
end entity;

architecture sim of tb_cpu is
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal pc_out, wb_data : std_logic_vector(7 downto 0);
  signal wb_we  : std_logic;
  signal wb_reg : std_logic_vector(2 downto 0);
begin
  uut : entity work.cpu_pipeline
    port map (clk => clk, rst => rst, pc_out => pc_out,
              wb_we => wb_we, wb_reg => wb_reg, wb_data_out => wb_data);

  clk <= not clk after 5 ns;          -- 100 MHz
  rst <= '0' after 22 ns;

  -- prints every register write-back in the Tcl console
  monitor : process (clk)
  begin
    if rising_edge(clk) and wb_we = '1' then
      report "R" & integer'image(to_integer(unsigned(wb_reg))) &
             " <= " & integer'image(to_integer(unsigned(wb_data)));
    end if;
  end process;
end architecture;

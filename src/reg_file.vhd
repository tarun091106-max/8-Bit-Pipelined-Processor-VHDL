library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- 8 registers x 8 bits, 2 async read ports, 1 sync write port
entity reg_file is
  port (
    clk, we : in  std_logic;
    ra1, ra2, wa : in std_logic_vector(2 downto 0);
    wd      : in  std_logic_vector(7 downto 0);
    rd1, rd2 : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of reg_file is
  type reg_array is array (0 to 7) of std_logic_vector(7 downto 0);
  signal regs : reg_array := (others => (others => '0'));
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if we = '1' then
        regs(to_integer(unsigned(wa))) <= wd;
      end if;
    end if;
  end process;

  rd1 <= regs(to_integer(unsigned(ra1)));
  rd2 <= regs(to_integer(unsigned(ra2)));
end architecture;

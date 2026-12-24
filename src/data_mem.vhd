library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- 128 x 8-bit data RAM, async read, sync write
entity data_mem is
  port (
    clk, we : in  std_logic;
    addr    : in  std_logic_vector(6 downto 0);
    wd      : in  std_logic_vector(7 downto 0);
    rd      : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of data_mem is
  type ram_t is array (0 to 127) of std_logic_vector(7 downto 0);
  signal ram : ram_t := (0 => x"0A",   -- 10
                         1 => x"03",   -- 3
                         others => x"00");
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if we = '1' then
        ram(to_integer(unsigned(addr))) <= wd;
      end if;
    end if;
  end process;

  rd <= ram(to_integer(unsigned(addr)));
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- 256 x 16-bit instruction ROM (the test program lives here)
-- Format: [15:13]=op  [12:10]=rd  [9:7]=rs  [6:4]=rt  [6:0]=addr
-- op: 000 NOP, 001 ADD, 010 SUB, 011 LOAD, 100 STORE
entity instr_mem is
  port (
    addr  : in  std_logic_vector(7 downto 0);
    instr : out std_logic_vector(15 downto 0)
  );
end entity;

architecture rtl of instr_mem is
  type rom_t is array (0 to 255) of std_logic_vector(15 downto 0);
  constant ROM : rom_t := (
    0 => x"6400",  -- LOAD  R1, [0]       R1 = 10
    1 => x"6801",  -- LOAD  R2, [1]       R2 = 3
    2 => x"2CA0",  -- ADD   R3, R1, R2    R3 = 13  (forward R2)
    3 => x"51A0",  -- SUB   R4, R3, R2    R4 = 10  (forward R3)
    4 => x"3630",  -- ADD   R5, R4, R3    R5 = 23  (forward R4)
    5 => x"8282",  -- STORE R5, [2]       mem[2] = 23 (forward R5)
    6 => x"5910",  -- SUB   R6, R2, R1    R6 = 249 (3-10 wraps to 0xF9)
    7 => x"8303",  -- STORE R6, [3]       mem[3] = 249
    8 => x"8184",  -- STORE R3, [4]       mem[4] = 13
    others => x"0000"  -- NOP
  );
begin
  instr <= ROM(to_integer(unsigned(addr)));
end architecture;

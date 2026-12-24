library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- 3-stage pipeline: IF -> ID -> EX (EX also does memory access + register write-back)
entity cpu_pipeline is
  port (
    clk, rst    : in  std_logic;
    pc_out      : out std_logic_vector(7 downto 0);
    wb_we       : out std_logic;
    wb_reg      : out std_logic_vector(2 downto 0);
    wb_data_out : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of cpu_pipeline is
  -- IF stage
  signal pc          : unsigned(7 downto 0) := (others => '0');
  signal instr_f     : std_logic_vector(15 downto 0);

  -- IF/ID register
  signal if_id_instr : std_logic_vector(15 downto 0) := (others => '0');

  -- ID stage
  signal op                         : std_logic_vector(2 downto 0);
  signal rd_idx, rs_idx, rt_idx     : std_logic_vector(2 downto 0);
  signal c_reg_write, c_mem_to_reg  : std_logic;
  signal c_mem_write, c_sub         : std_logic;
  signal rf_a, rf_b, id_a, id_b     : std_logic_vector(7 downto 0);

  -- ID/EX register
  signal ex_reg_write, ex_mem_to_reg : std_logic := '0';
  signal ex_mem_write, ex_sub        : std_logic := '0';
  signal ex_a, ex_b  : std_logic_vector(7 downto 0) := (others => '0');
  signal ex_rd       : std_logic_vector(2 downto 0) := (others => '0');
  signal ex_addr     : std_logic_vector(6 downto 0) := (others => '0');

  -- EX stage
  signal alu_y, mem_rdata, wb_data : std_logic_vector(7 downto 0);
  signal alu_zero : std_logic;
begin
  ---------------- IF ----------------
  u_imem : entity work.instr_mem
    port map (addr => std_logic_vector(pc), instr => instr_f);

  ---------------- ID ----------------
  op     <= if_id_instr(15 downto 13);
  rd_idx <= if_id_instr(12 downto 10);
  rs_idx <= if_id_instr(9 downto 7);
  rt_idx <= if_id_instr(6 downto 4);

  u_ctrl : entity work.control_unit
    port map (op => op, reg_write => c_reg_write, mem_to_reg => c_mem_to_reg,
              mem_write => c_mem_write, alu_sub => c_sub);

  u_rf : entity work.reg_file
    port map (clk => clk, we => ex_reg_write, ra1 => rs_idx, ra2 => rt_idx,
              wa => ex_rd, wd => wb_data, rd1 => rf_a, rd2 => rf_b);

  -- forwarding: result in EX this cycle is bypassed to the instruction in ID
  id_a <= wb_data when (ex_reg_write = '1' and ex_rd = rs_idx) else rf_a;
  id_b <= wb_data when (ex_reg_write = '1' and ex_rd = rt_idx) else rf_b;

  ---------------- EX ----------------
  u_alu : entity work.alu
    port map (a => ex_a, b => ex_b, sub => ex_sub, y => alu_y, zero => alu_zero);

  u_dmem : entity work.data_mem
    port map (clk => clk, we => ex_mem_write, addr => ex_addr, wd => ex_a, rd => mem_rdata);

  wb_data <= mem_rdata when ex_mem_to_reg = '1' else alu_y;

  ---------------- pipeline registers ----------------
  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        pc            <= (others => '0');
        if_id_instr   <= (others => '0');
        ex_reg_write  <= '0';
        ex_mem_to_reg <= '0';
        ex_mem_write  <= '0';
        ex_sub        <= '0';
        ex_a          <= (others => '0');
        ex_b          <= (others => '0');
        ex_rd         <= (others => '0');
        ex_addr       <= (others => '0');
      else
        pc            <= pc + 1;
        if_id_instr   <= instr_f;                       -- IF/ID
        ex_reg_write  <= c_reg_write;                   -- ID/EX
        ex_mem_to_reg <= c_mem_to_reg;
        ex_mem_write  <= c_mem_write;
        ex_sub        <= c_sub;
        ex_a          <= id_a;
        ex_b          <= id_b;
        ex_rd         <= rd_idx;
        ex_addr       <= if_id_instr(6 downto 0);
      end if;
    end if;
  end process;

  pc_out      <= std_logic_vector(pc);
  wb_we       <= ex_reg_write;
  wb_reg      <= ex_rd;
  wb_data_out <= wb_data;
end architecture;

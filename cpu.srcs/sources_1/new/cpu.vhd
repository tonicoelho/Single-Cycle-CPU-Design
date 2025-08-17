library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity cpu is
    Port (
        clk : in std_logic;
        rst : in std_logic;
        -- Outputs for monitoring and testing
        alu_result_out : out std_logic_vector(31 downto 0);
        write_data_out : out std_logic_vector(31 downto 0);
        write_reg_out  : out std_logic_vector(4 downto 0);
        read_data1_out : out std_logic_vector(31 downto 0);
        read_data2_out : out std_logic_vector(31 downto 0);
        pc_out         : out std_logic_vector(31 downto 0);  -- Program Counter output for testing
        instr_out      : out std_logic_vector(31 downto 0)  -- Instruction output for testing
    );
end cpu;

architecture Behavioral of cpu is
    component  contr_unit is
        Port (
        instruction: in std_logic_vector(31 downto 0);
        RegDst, Branch, MemRead, MemtoReg, MemWrite, ALUSrc, RegWrite: out std_logic;
        AluOp: out std_logic_vector(1 downto 0)
         );
    end component ;
    

    component reg32 is
        Port (
            regin: in std_logic_vector (31 downto 0);
            regout: out std_logic_vector (31 downto 0);
            clk, rst, load: in std_logic
        );
    end component;

    component mem_sys is
        Port (
            mem_addr : in std_logic_vector (8 downto 0);
            ram_din : in std_logic_vector (31 downto 0);
            clk : in std_logic;
            rst : in std_logic;
            we : in std_logic_vector(0 downto 0);
            sel : in std_logic;
            mem_out : out std_logic_vector (31 downto 0)
        );
    end component;

    component register_file is
        Port (
            raddr1, raddr2, waddr: in std_logic_vector(4 downto 0);
            wdata: in std_logic_vector(31 downto 0);
            rdata1, rdata2: out std_logic_vector (31 downto 0);
            clk, rst, we: in std_logic
        );
    end component;

    component ALU is
        port (
            port1, port2: in std_logic_vector(31 downto 0);
            ALUcntrl: in std_logic_vector(5 downto 0);
            N_flag, Z_flag, C_flag, V_flag: out std_logic;
            ALUout: out std_logic_vector(31 downto 0)
        );
    end component;
    
    

    -- Signals for the CPU
    signal pc_sig_curr, pc_sig_next, instruction_sig, rdata1_sig, rdata2_sig, wdata_sig: std_logic_vector (31 downto 0);
    signal waddr_sig: std_logic_vector (4 downto 0);
    signal immediate_value: std_logic_vector (31 downto 0);
    signal ALU_src2: std_logic_vector (31 downto 0);
    
    signal ALUcntrl_sig: std_logic_vector (5 downto 0);
    
    -- Control signals
    signal RegDst_sig, Branch_sig, MemRead_sig, Z_flag_sig, N_flag_sig, MemtoReg_sig, MemWrite_sig, C_flag_sig, ALUSrc_sig,V_flag_sig, RegWrite_sig: std_logic;
    signal AluOp_sig: std_logic_vector(1 downto 0);
begin

    -- Instantiate components and interconnects
    pc_unit: reg32 port map (
        regin => pc_sig_next,
        regout => pc_sig_curr,
        clk => clk,
        rst => rst,
        load => '1'
    );
    
    cntrl_unit : contr_unit port map (instruction => instruction_sig(31 downto 26), RegDst => RegDst_sig , Branch => Branch_sig , MemRead => MemRead_sig , MemtoReg => MemtoReg_sig , AluOp => AluOp_sig , MemWrite => MemWrite_sig , ALUSrc => ALUSrc_sig , RegWrite=> RegWrite_sig);

    pc_sig_next <= std_logic_vector(unsigned(pc_sig_curr) + X"00000001");

    instr_memory: mem_sys port map (
        mem_addr => pc_sig_curr(8 downto 0),
        ram_din => (others => '0'),
        clk => clk,
        rst => rst,
        we => "0",
        sel => '1',
        mem_out => instruction_sig
    );

    registers: register_file port map (
        raddr1 => instruction_sig(25 downto 21),
        raddr2 => instruction_sig(20 downto 16),
        waddr => waddr_sig,
        wdata => wdata_sig,
        rdata1 => rdata1_sig,
        rdata2 => rdata2_sig,
        clk => clk,
        rst => rst,
        we => RegWrite_sig
    );

ALUcntrl_sig <= instruction_sig(5 downto 0) when AluOp_sig = "11" else "000000";

  alu_unit: ALU port map (
        port1 => rdata1_sig,
        port2 => ALU_src2,
        ALUcntrl => ALUcntrl_sig ,  
        N_flag => N_flag_sig,
        Z_flag => Z_flag_sig,
        C_flag => C_flag_sig,
        V_flag => V_flag_sig,
        ALUout => alu_result_out
    );

    -- Output assignments for testbench monitoring
    pc_out <= pc_sig_curr;
    instr_out <= instruction_sig;
    write_data_out <= wdata_sig;
    write_reg_out <= waddr_sig;
    read_data1_out <= rdata1_sig;
    read_data2_out <= rdata2_sig;

end Behavioral;


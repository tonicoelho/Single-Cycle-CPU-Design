library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity top_CPU_tb is
end top_CPU_tb;

architecture Behavioral of top_CPU_tb is
    -- Component declaration for the top_CPU
    component  cpu is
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
    end component ;
    -- Signal declarations
    signal clk : std_logic;
    signal rst : std_logic := '1';  -- Start with the reset asserted
    signal alu_result : std_logic_vector(31 downto 0);
    signal write_data : std_logic_vector(31 downto 0);
    signal write_reg  : std_logic_vector(4 downto 0);
    signal read_data1 : std_logic_vector(31 downto 0);
    signal read_data2 : std_logic_vector(31 downto 0);
    signal address    : std_logic_vector(31 downto 0);
    signal read_reg1  : std_logic_vector(4 downto 0);
    signal read_reg2  : std_logic_vector(4 downto 0);
    signal instr      : std_logic_vector(31 downto 0);
    signal pc_out_sig : std_logic_vector(31 downto 0);

    -- Clock period definition
    constant clk_period : time := 10 ns;

begin
    -- Instantiate the top_CPU
    uut: cpu
        port map (
            clk => clk,
            rst => rst,
            alu_result_out => alu_result,
            write_data_out => write_data,
            write_reg_out  => write_reg,
            read_data1_out => read_data1,
            read_data2_out => read_data2,
            instr_out      => instr,
            pc_out => pc_out_sig
        );

    -- Clock process definition
    process
    begin
        clk <= '1';
        wait for clk_period/2;
        clk <= '0';
        wait for clk_period/2;
    end process;

    -- Stimulus process
    process
    begin     
        -- Initialize inputs
        rst <= '1';  
        wait for clk_period*2;  -- hold reset state for two cycles
        rst <= '0';

        -- Run the CPU for a specific number of clock cycles
        for i in 1 to 10 loop
            wait for clk_period;
        end loop;

        -- Optionally check outputs and internal states here
        -- Example: assert (instr = expected_instr) report "Instruction mismatch!" severity error;

        -- End the simulation
        wait;
    end process;

end Behavioral;

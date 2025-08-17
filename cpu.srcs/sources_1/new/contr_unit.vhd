library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity contr_unit is
    Port (
        instruction : in std_logic_vector(31 downto 0);
        RegDst      : out std_logic;
        Branch      : out std_logic;
        MemRead     : out std_logic;
        MemtoReg    : out std_logic;
        AluOp       : out std_logic_vector(1 downto 0);
        MemWrite    : out std_logic;
        ALUSrc      : out std_logic;
        RegWrite    : out std_logic;
        ALUcntrl    : out std_logic_vector(3 downto 0) -- 4-bit control signal for ALU
    );
end contr_unit;

architecture Behavioral of contr_unit is
    -- Constants for instruction opcodes
    constant R_TYPE : std_logic_vector(5 downto 0) := "000000"; -- R-type instructions
    constant LW     : std_logic_vector(5 downto 0) := "100011"; -- Load word
    constant SW     : std_logic_vector(5 downto 0) := "101011"; -- Store word
    constant BEQ    : std_logic_vector(5 downto 0) := "000100"; -- Branch on equal
    -- Add more constants for different instruction opcodes as needed
    
    -- Constants for function codes (R-type instructions)
    constant FUNC_ADD  : std_logic_vector(5 downto 0) := "100000"; -- ADD function code
    constant FUNC_SUB  : std_logic_vector(5 downto 0) := "100010"; -- SUB function code
    constant FUNC_AND  : std_logic_vector(5 downto 0) := "100100"; -- AND function code
    constant FUNC_OR   : std_logic_vector(5 downto 0) := "100101"; -- OR function code
    constant FUNC_SLT  : std_logic_vector(5 downto 0) := "101010"; -- SLT function code
    -- Add more constants for different R-type function codes as needed

    signal opcode : std_logic_vector(5 downto 0);
    signal funct  : std_logic_vector(5 downto 0);
begin
    -- Extract opcode and funct fields from instruction
    opcode <= instruction(31 downto 26);
    funct  <= instruction(5 downto 0);

    process (opcode, funct)
    begin
        -- Initialize control signals to their default values
        RegDst    <= '0';
        Branch    <= '0';
        MemRead   <= '0';
        MemtoReg  <= '0';
        AluOp     <= "00";
        MemWrite  <= '0';
        ALUSrc    <= '0';
        RegWrite  <= '0';
        ALUcntrl  <= "0000";

        if opcode = R_TYPE then -- R-type instructions
            -- Set control signals for R-type
            RegDst    <= '1';
            ALUSrc    <= '0';
            MemtoReg  <= '0';
            RegWrite  <= '1';
            MemRead   <= '0';
            MemWrite  <= '0';
            Branch    <= '0';
            AluOp     <= "10"; -- ALU operation for R-type
            
            -- Decode the funct to set the ALU control
            case funct is
                when FUNC_ADD => ALUcntrl <= "0010"; -- ADD
                when FUNC_SUB => ALUcntrl <= "0110"; -- SUB
                when FUNC_AND => ALUcntrl <= "0000"; -- AND
                when FUNC_OR  => ALUcntrl <= "0001"; -- OR
                when FUNC_SLT => ALUcntrl <= "0111"; -- SLT
                when others   => ALUcntrl <= "1111"; -- Invalid funct code
            end case;
        elsif opcode = LW then
            -- Set control signals for Load Word
            RegDst    <= '0';
            ALUSrc    <= '1';
            MemtoReg  <= '1';
            RegWrite  <= '1';
            MemRead   <= '1';
            MemWrite  <= '0';
            Branch    <= '0';
            AluOp     <= "00"; -- ALU operation for load (addition)
        elsif opcode = SW then
            -- Set control signals for Store Word
            RegDst    <= 'X'; -- Don't care
            ALUSrc    <= '1';
            MemtoReg  <= 'X'; -- Don't care
            RegWrite  <= '0';
            MemRead   <= '0';
            MemWrite  <= '1';
            Branch    <= '0';
            AluOp     <= "00"; -- ALU operation for store (addition)
        elsif opcode = BEQ then
            -- Set control signals for Branch on Equal
            RegDst    <= 'X'; -- Don't care
            ALUSrc    <= '0';
            MemtoReg  <= 'X'; -- Don't care
            RegWrite  <= '0';
            MemRead   <= '0';
            MemWrite  <= '0';
            Branch    <= '1';
            AluOp     <= "01"; -- ALU operation for branch (subtraction)
        else
            -- Set control signals for other instruction types (I-type, J-type)
        
        end if;
    end process;
end Behavioral;




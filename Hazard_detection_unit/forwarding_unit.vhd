library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity forwarding_unit is
    Port ( ID_EX_Rs, ID_EX_Rt   : in std_logic_vector(4 downto 0);
           EX_MEM_Rd, MEM_WB_Rd : in std_logic_vector(4 downto 0);
           EX_MEM_RegWrite      : in std_logic;
           MEM_WB_RegWrite      : in std_logic;
           ForwardA, ForwardB   : out std_logic_vector(1 downto 0));
end forwarding_unit;

architecture Behavioral of forwarding_unit is
begin
    ForwardA <= "10" when EX_MEM_RegWrite = '1' and EX_MEM_Rd /= "00000" and EX_MEM_Rd = ID_EX_Rs else
                "01" when MEM_WB_RegWrite = '1' and MEM_WB_Rd /= "00000" and MEM_WB_Rd = ID_EX_Rs else
                "00";
    ForwardB <= "10" when EX_MEM_RegWrite = '1' and EX_MEM_Rd /= "00000" and EX_MEM_Rd = ID_EX_Rt else
                "01" when MEM_WB_RegWrite = '1' and MEM_WB_Rd /= "00000" and MEM_WB_Rd = ID_EX_Rt else
                "00";
end Behavioral;
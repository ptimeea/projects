library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity branch_adder is
    Port ( next_address   : in std_logic_vector(31 downto 0);
           ext_imm        : in std_logic_vector(31 downto 0);
           branch_address : out std_logic_vector(31 downto 0));
end branch_adder;

architecture Behavioral of branch_adder is
begin
    branch_address <= std_logic_vector(unsigned(next_address) +
                                       unsigned(ext_imm(29 downto 0) & "00"));
end Behavioral;
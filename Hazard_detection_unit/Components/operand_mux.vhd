library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity operand_mux is
    Port ( register_data : in std_logic_vector(31 downto 0);
           ex_mem_data   : in std_logic_vector(31 downto 0);
           mem_wb_data   : in std_logic_vector(31 downto 0);
           select_source : in std_logic_vector(1 downto 0);
           result_data   : out std_logic_vector(31 downto 0));
end operand_mux;

architecture Behavioral of operand_mux is
begin
    with select_source select
        result_data <= register_data when "00",
                       mem_wb_data   when "01",
                       ex_mem_data   when "10",
                       (others => '0') when others;
end Behavioral;
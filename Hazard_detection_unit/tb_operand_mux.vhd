library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_operand_mux is
end tb_operand_mux;

architecture sim of tb_operand_mux is
    signal sel : std_logic_vector(1 downto 0) := "00";
    signal res : std_logic_vector(31 downto 0);
begin
    dut: entity work.operand_mux port map (
        register_data => X"11111111", ex_mem_data => X"22222222",
        mem_wb_data => X"33333333", select_source => sel, result_data => res);

    process
    begin
        sel <= "00"; wait for 10 ns;
        assert res = X"11111111" report "T1 gresit" severity error;
        sel <= "01"; wait for 10 ns;
        assert res = X"33333333" report "T2 gresit" severity error;
        sel <= "10"; wait for 10 ns;
        assert res = X"22222222" report "T3 gresit" severity error;
        sel <= "11"; wait for 10 ns;
        assert res = X"00000000" report "T4 gresit" severity error;

        report "Test operand_mux terminat";
        wait;
    end process;
end sim;
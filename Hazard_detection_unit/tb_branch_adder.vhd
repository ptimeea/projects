library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_branch_adder is
end tb_branch_adder;

architecture sim of tb_branch_adder is
    signal pc4, imm, target : std_logic_vector(31 downto 0) := (others => '0');
begin
    dut: entity work.branch_adder port map (
        next_address => pc4, ext_imm => imm, branch_address => target);

    process
    begin
        pc4 <= X"00000024"; imm <= X"00000013"; wait for 10 ns;   -- salt inainte
        assert target = X"00000070" report "T1 gresit" severity error;
        pc4 <= X"00000010"; imm <= X"FFFFFFFD"; wait for 10 ns;   -- salt inapoi
        assert target = X"00000004" report "T2 gresit" severity error;
        pc4 <= X"00000008"; imm <= X"00000000"; wait for 10 ns;
        assert target = X"00000008" report "T3 gresit" severity error;

        report "Test branch_adder terminat";
        wait;
    end process;
end sim;
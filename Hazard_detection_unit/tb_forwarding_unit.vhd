library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_forwarding_unit is
end tb_forwarding_unit;

architecture sim of tb_forwarding_unit is
    signal rs, rt, ex_rd, wb_rd : std_logic_vector(4 downto 0) := "00000";
    signal ex_we, wb_we : std_logic := '0';
    signal fa, fb : std_logic_vector(1 downto 0);
begin
    dut: entity work.forwarding_unit port map (
        ID_EX_Rs => rs, ID_EX_Rt => rt, EX_MEM_Rd => ex_rd, MEM_WB_Rd => wb_rd,
        EX_MEM_RegWrite => ex_we, MEM_WB_RegWrite => wb_we,
        ForwardA => fa, ForwardB => fb);

    process
    begin
        -- 1. fara dependente
        rs <= "00001"; rt <= "00010"; ex_rd <= "00011"; wb_rd <= "00100";
        ex_we <= '1'; wb_we <= '1'; wait for 10 ns;
        assert fa = "00" and fb = "00" report "T1 gresit" severity error;
        -- 2. EX/MEM catre A
        ex_rd <= "00001"; wait for 10 ns;
        assert fa = "10" and fb = "00" report "T2 gresit" severity error;
        -- 3. MEM/WB catre B
        ex_rd <= "00011"; wb_rd <= "00010"; wait for 10 ns;
        assert fa = "00" and fb = "01" report "T3 gresit" severity error;
        -- 4. ambele potrivite: EX/MEM are prioritate
        ex_rd <= "00001"; wb_rd <= "00001"; wait for 10 ns;
        assert fa = "10" report "T4 gresit" severity error;
        -- 5. RegWrite = 0: nu se face forwarding
        ex_we <= '0'; wb_we <= '0'; wait for 10 ns;
        assert fa = "00" report "T5 gresit" severity error;
        -- 6. registrul $0 este ignorat
        rs <= "00000"; rt <= "00000"; ex_rd <= "00000"; wb_rd <= "00000";
        ex_we <= '1'; wb_we <= '1'; wait for 10 ns;
        assert fa = "00" and fb = "00" report "T6 gresit" severity error;

        report "Test forwarding_unit terminat";
        wait;
    end process;
end sim;
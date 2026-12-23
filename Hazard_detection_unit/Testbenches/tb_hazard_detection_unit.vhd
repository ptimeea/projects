library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_hazard_detection_unit is
end tb_hazard_detection_unit;

architecture sim of tb_hazard_detection_unit is
    signal memread, urs, urt : std_logic := '0';
    signal exrt, rs, rt : std_logic_vector(4 downto 0) := "00000";
    signal pcw, ifw, fl : std_logic;
begin
    dut: entity work.hazard_detection_unit port map (
        ID_EX_MemRead => memread, ID_EX_Rt => exrt, IF_ID_Rs => rs, IF_ID_Rt => rt,
        IF_ID_UsesRs => urs, IF_ID_UsesRt => urt,
        PCWrite => pcw, IF_ID_Write => ifw, ID_EX_Flush => fl);

    process
    begin
        -- 1. dependenta pe rs: stall
        memread <= '1'; urs <= '1'; urt <= '1';
        exrt <= "00010"; rs <= "00010"; rt <= "00011"; wait for 10 ns;
        assert pcw = '0' and ifw = '0' and fl = '1' report "T1 gresit" severity error;
        -- 2. dependenta pe rt: stall
        rs <= "00011"; rt <= "00010"; wait for 10 ns;
        assert fl = '1' report "T2 gresit" severity error;
        -- 3. rt nu este sursa: fara stall
        urt <= '0'; wait for 10 ns;
        assert fl = '0' report "T3 gresit" severity error;
        -- 4. in EX nu este lw: fara stall
        urt <= '1'; memread <= '0'; wait for 10 ns;
        assert fl = '0' and pcw = '1' and ifw = '1' report "T4 gresit" severity error;
        -- 5. registrul $0: fara stall
        memread <= '1'; exrt <= "00000"; rs <= "00000"; rt <= "00000"; wait for 10 ns;
        assert fl = '0' report "T5 gresit" severity error;

        report "Test hazard_detection_unit terminat";
        wait;
    end process;
end sim;
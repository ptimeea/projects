library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_cycle_counter is
end tb_cycle_counter;

architecture sim of tb_cycle_counter is
    signal clk, rst, en, stop : std_logic := '0';
    signal count : std_logic_vector(15 downto 0);
begin
    dut: entity work.cycle_counter port map (clk => clk, rst => rst, en => en, stop => stop, count => count);

    clk <= not clk after 5 ns;

    process
        procedure cicli(n : integer) is
        begin
            for i in 1 to n loop wait until falling_edge(clk); end loop;
        end procedure;
    begin
        en <= '1'; cicli(3);
        assert count = X"0003" report "T1 gresit" severity error;   -- numara
        en <= '0'; cicli(2);
        assert count = X"0003" report "T2 gresit" severity error;   -- en = 0
        en <= '1'; stop <= '1'; cicli(1); stop <= '0'; cicli(3);
        assert count = X"0003" report "T3 gresit" severity error;   -- oprit
        rst <= '1'; cicli(1); rst <= '0';
        assert count = X"0000" report "T4 gresit" severity error;   -- reset
        report "Test cycle_counter terminat";
        wait;
    end process;
end sim;
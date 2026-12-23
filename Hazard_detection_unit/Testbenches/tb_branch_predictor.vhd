library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_branch_predictor is
end tb_branch_predictor;

architecture sim of tb_branch_predictor is
    signal clk, rst, update, taken, pred : std_logic := '0';
    signal dyn : std_logic := '1';
    signal idx : std_logic_vector(3 downto 0) := "0010";
begin
    dut: entity work.branch_predictor port map (
        clk => clk, rst => rst, en => '1', dynamic_mode => dyn,
        read_index => idx, predict_taken => pred,
        update => update, update_index => idx, actual_taken => taken);

    clk <= not clk after 5 ns;

    process
        procedure salt(t : std_logic) is
        begin
            update <= '1'; taken <= t;
            wait until falling_edge(clk);
            update <= '0';
        end procedure;
    begin
        wait until falling_edge(clk);
        assert pred = '0' report "T1 gresit" severity error;   -- 01
        salt('1');
        assert pred = '1' report "T2 gresit" severity error;   -- 10
        salt('1'); salt('1');                                  -- 11, saturat
        salt('0');
        assert pred = '1' report "T3 gresit" severity error;   -- 10
        salt('0');
        assert pred = '0' report "T4 gresit" severity error;   -- 01
        salt('0'); salt('0'); salt('1');                       -- 00, apoi 01
        assert pred = '0' report "T5 gresit" severity error;
        salt('1');
        assert pred = '1' report "T6 gresit" severity error;   -- 10
        dyn <= '0'; wait for 1 ns;
        assert pred = '0' report "T7 gresit" severity error;   -- static
        dyn <= '1';
        rst <= '1'; wait until falling_edge(clk); rst <= '0';
        assert pred = '0' report "T8 gresit" severity error;   -- reset

        report "Test branch_predictor terminat";
        wait;
    end process;
end sim;
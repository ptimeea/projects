library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_pipe_reg is
end tb_pipe_reg;

architecture sim of tb_pipe_reg is
    signal clk, rst, en, flush : std_logic := '0';
    signal d, q : std_logic_vector(7 downto 0) := (others => '0');
begin
    dut: entity work.pipe_reg
        generic map (WIDTH => 8)
        port map (clk => clk, rst => rst, en => en, flush => flush, d => d, q => q);

    clk <= not clk after 5 ns;

    process
    begin
        d <= X"AB"; en <= '1'; wait until falling_edge(clk);
        assert q = X"AB" report "T1 gresit" severity error;   -- incarcare
        d <= X"CD"; en <= '0'; wait until falling_edge(clk);
        assert q = X"AB" report "T2 gresit" severity error;   -- stall
        en <= '1'; flush <= '1'; wait until falling_edge(clk);
        assert q = X"00" report "T3 gresit" severity error;   -- flush
        flush <= '0'; wait until falling_edge(clk);
        rst <= '1'; wait until falling_edge(clk);
        assert q = X"00" report "T4 gresit" severity error;   -- reset
        report "Test pipe_reg terminat";
        wait;
    end process;
end sim;
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_branch_control is
end tb_branch_control;

architecture sim of tb_branch_control is
    signal jump, isb, pred, beq, bgez, zero, gez, pex : std_logic := '0';
    signal take, actual, upd, wrong, redir, fl : std_logic;
    signal corr, raddr : std_logic_vector(31 downto 0);
begin
    dut: entity work.branch_control port map (
        jump_ID => jump, is_branch_ID => isb, prediction => pred,
        jump_address => X"00000010", target_ID => X"00000020",
        beq_EX => beq, bgez_EX => bgez, zero => zero, gez => gez, predicted_EX => pex,
        target_EX => X"00000030", next_EX => X"00000040",
        taken_ID => take, actual_taken => actual, update => upd, mispredict => wrong,
        correct_address => corr, redirect_ID => redir, redirect_address => raddr,
        flush_IF_ID => fl);

    process
    begin
        wait for 10 ns;
        assert redir = '0' and wrong = '0' and fl = '0' report "T1 gresit" severity error;
        jump <= '1'; wait for 10 ns;                              -- j
        assert redir = '1' and raddr = X"00000010" and fl = '1' report "T2 gresit" severity error;
        jump <= '0'; isb <= '1'; pred <= '1'; wait for 10 ns;     -- prezis "sare"
        assert take = '1' and raddr = X"00000020" and fl = '1' report "T3 gresit" severity error;
        isb <= '0'; pred <= '0'; beq <= '1'; zero <= '1'; wait for 10 ns;
        assert wrong = '1' and corr = X"00000030" and fl = '1' report "T4 gresit" severity error;
        pex <= '1'; wait for 10 ns;                               -- prezis corect
        assert wrong = '0' and upd = '1' and actual = '1' report "T5 gresit" severity error;
        zero <= '0'; wait for 10 ns;                              -- nu trebuia sa sara
        assert wrong = '1' and corr = X"00000040" report "T6 gresit" severity error;
        beq <= '0'; pex <= '0'; bgez <= '1'; gez <= '1'; wait for 10 ns;
        assert wrong = '1' and corr = X"00000030" report "T7 gresit" severity error;
        report "Test branch_control terminat";
        wait;
    end process;
end sim;
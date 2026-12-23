library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_mips is
end tb_mips;

architecture sim of tb_mips is
    signal clk  : std_logic := '0';
    signal btn  : std_logic_vector(4 downto 0) := "00000";
    signal sw   : std_logic_vector(15 downto 0) := (others => '0');
    signal led  : std_logic_vector(15 downto 0);
    signal an   : std_logic_vector(3 downto 0);
    signal cat  : std_logic_vector(6 downto 0);
    signal done : boolean := false;

    -- din segmente inapoi in cifra hexazecimala
    function hex(c : std_logic_vector(6 downto 0)) return std_logic_vector is
        type table_t is array (0 to 15) of std_logic_vector(6 downto 0);
        constant T : table_t := (
            "1000000", "1111001", "0100100", "0110000", "0011001", "0010010", "0000010", "1111000",
            "0000000", "0010000", "0001000", "0000011", "1000110", "0100001", "0000110", "0001110");
    begin
        for i in 0 to 15 loop
            if c = T(i) then return std_logic_vector(to_unsigned(i, 4)); end if;
        end loop;
        return "XXXX";
    end function;
begin
    dut: entity work.test_env
        generic map (MPG_BITS => 2, SSD_BITS => 4)   -- valori mici doar pentru simulare
        port map (clk => clk, btn => btn, sw => sw, led => led, an => an, cat => cat);

    clk <= not clk after 5 ns when not done else '0';

    process
        variable value  : std_logic_vector(15 downto 0);
        variable cycles : integer;
        variable found  : boolean;

        procedure wait_clk(n : integer) is
        begin
            for i in 1 to n loop wait until rising_edge(clk); end loop;
        end procedure;

        procedure press is          -- o apasare = un ciclu al procesorului
        begin
            btn(0) <= '1'; wait_clk(8);
            btn(0) <= '0'; wait_clk(8);
        end procedure;

        procedure read_display is   -- citeste cele 4 cifre
        begin
            for i in 1 to 16 loop
                wait until falling_edge(clk);
                case an is
                    when "1110" => value(3 downto 0)   := hex(cat);
                    when "1101" => value(7 downto 4)   := hex(cat);
                    when "1011" => value(11 downto 8)  := hex(cat);
                    when "0111" => value(15 downto 12) := hex(cat);
                    when others => null;
                end case;
            end loop;
        end procedure;
    begin
        for mode in 0 to 1 loop
            if mode = 0 then sw(15) <= '0'; else sw(15) <= '1'; end if;
            btn(1) <= '1'; wait_clk(4); btn(1) <= '0'; wait_clk(4);

            -- numara ciclii pana la bucla finala (PC+4 = 0x40)
            sw(7 downto 5) <= "001";
            cycles := 0;
            read_display;
            while value /= X"0040" and cycles < 300 loop
                press; cycles := cycles + 1;
                read_display;
            end loop;
            assert value = X"0040" report "programul nu s-a terminat" severity error;

            -- rezultatul citit din memorie trebuie sa apara in WB
            sw(7 downto 5) <= "111";
            found := false;
            for i in 1 to 8 loop
                press; read_display;
                if value = X"0004" then found := true; end if;
            end loop;
            assert found report "rezultat gresit" severity error;

            if mode = 0 then
                report "Predictie statica: cicli = " & integer'image(cycles);
            else
                report "Predictie dinamica: cicli = " & integer'image(cycles);
            end if;
        end loop;

        report "Test tb_mips terminat";
        done <= true;
        wait;
    end process;
end sim;
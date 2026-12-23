library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity branch_predictor is
    Port ( clk, rst, en    : in std_logic;
           dynamic_mode    : in std_logic;   -- 0: static (not taken), 1: BHT
           read_index      : in std_logic_vector(3 downto 0);   -- din ID
           predict_taken   : out std_logic;
           update          : in std_logic;   -- in EX este un salt
           update_index    : in std_logic_vector(3 downto 0);
           actual_taken    : in std_logic);
end branch_predictor;

architecture Behavioral of branch_predictor is
    type bht_type is array (0 to 15) of unsigned(1 downto 0);
    signal bht : bht_type := (others => "01");     -- weakly not taken
begin
    process(clk)
        variable i : integer range 0 to 15;
    begin
        if rising_edge(clk) then
            if rst = '1' then
                bht <= (others => "01");
            elsif en = '1' and update = '1' then
                i := to_integer(unsigned(update_index));
                if actual_taken = '1' then
                    if bht(i) /= "11" then bht(i) <= bht(i) + 1; end if;
                else
                    if bht(i) /= "00" then bht(i) <= bht(i) - 1; end if;
                end if;
            end if;
        end if;
    end process;

    predict_taken <= dynamic_mode and bht(to_integer(unsigned(read_index)))(1);
end Behavioral;
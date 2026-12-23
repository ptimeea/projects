library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity cycle_counter is
    Port ( clk, rst, en : in std_logic;
           stop         : in std_logic;   -- sw a ajuns in MEM
           count        : out std_logic_vector(15 downto 0));
end cycle_counter;

architecture Behavioral of cycle_counter is
    signal c    : unsigned(15 downto 0) := (others => '0');
    signal done : std_logic := '0';
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                c <= (others => '0');
                done <= '0';
            elsif en = '1' then
                if stop = '1' then
                    done <= '1';
                elsif done = '0' then
                    c <= c + 1;
                end if;
            end if;
        end if;
    end process;
    count <= std_logic_vector(c);
end Behavioral;
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity pipe_reg is
    Generic ( WIDTH : natural := 32 );
    Port ( clk, rst, en, flush : in std_logic;
           d : in std_logic_vector(WIDTH-1 downto 0);
           q : out std_logic_vector(WIDTH-1 downto 0));
end pipe_reg;

architecture Behavioral of pipe_reg is
    signal r : std_logic_vector(WIDTH-1 downto 0) := (others => '0');
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                r <= (others => '0');
            elsif en = '1' then              -- en = 0: stall
                if flush = '1' then
                    r <= (others => '0');    -- bubble
                else
                    r <= d;
                end if;
            end if;
        end if;
    end process;
    q <= r;
end Behavioral;
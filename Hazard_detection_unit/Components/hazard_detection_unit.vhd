library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity hazard_detection_unit is
    Port ( ID_EX_MemRead : in std_logic;
           ID_EX_Rt      : in std_logic_vector(4 downto 0);
           IF_ID_Rs      : in std_logic_vector(4 downto 0);
           IF_ID_Rt      : in std_logic_vector(4 downto 0);
           IF_ID_UsesRs  : in std_logic;
           IF_ID_UsesRt  : in std_logic;
           PCWrite       : out std_logic;
           IF_ID_Write   : out std_logic;
           ID_EX_Flush   : out std_logic);
end hazard_detection_unit;

architecture Behavioral of hazard_detection_unit is
    signal hazard : std_logic;
begin
    hazard <= '1' when ID_EX_MemRead = '1' and ID_EX_Rt /= "00000" and
                       ((IF_ID_UsesRs = '1' and ID_EX_Rt = IF_ID_Rs) or
                        (IF_ID_UsesRt = '1' and ID_EX_Rt = IF_ID_Rt))
              else '0';

    PCWrite     <= not hazard;
    IF_ID_Write <= not hazard;
    ID_EX_Flush <= hazard;
end Behavioral;
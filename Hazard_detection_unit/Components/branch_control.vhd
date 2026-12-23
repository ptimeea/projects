library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity branch_control is
    Port ( -- ID
           jump_ID, is_branch_ID, prediction : in std_logic;
           jump_address, target_ID : in std_logic_vector(31 downto 0);
           -- EX
           beq_EX, bgez_EX, zero, gez, predicted_EX : in std_logic;
           target_EX, next_EX : in std_logic_vector(31 downto 0);
           -- iesiri
           taken_ID, actual_taken, update, mispredict : out std_logic;
           redirect_ID, flush_IF_ID : out std_logic;
           correct_address, redirect_address : out std_logic_vector(31 downto 0));
end branch_control;

architecture Behavioral of branch_control is
    signal take, actual, branch_EX, wrong : std_logic;
begin
    -- ID: urmam predictia
    take <= is_branch_ID and prediction;
    taken_ID <= take;
    redirect_ID <= jump_ID or take;
    redirect_address <= target_ID when take = '1' else jump_address;

    -- EX: verificam predictia
    branch_EX <= beq_EX or bgez_EX;
    actual <= (beq_EX and zero) or (bgez_EX and gez);
    wrong <= branch_EX and (actual xor predicted_EX);
    update <= branch_EX;
    actual_taken <= actual;
    mispredict <= wrong;
    correct_address <= target_EX when actual = '1' else next_EX;

    flush_IF_ID <= wrong or jump_ID or take;
end Behavioral;
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.std_logic_unsigned.all;
use ieee.numeric_std.all;

entity test_env is
    Generic ( MPG_BITS : natural := 16;
          SSD_BITS : natural := 17 );
    Port ( clk : in STD_LOGIC;
           btn : in STD_LOGIC_VECTOR (4 downto 0);
           sw : in STD_LOGIC_VECTOR (15 downto 0);
           led : out STD_LOGIC_VECTOR (15 downto 0);
           an : out STD_LOGIC_VECTOR (3 downto 0);
           cat : out STD_LOGIC_VECTOR (6 downto 0));
end test_env;

architecture Behavioral of test_env is
component IFetch
    Port(
    Jump: in std_logic;
    JumpAddress: in std_logic_vector(31 downto 0);
    PcSrc: in std_logic;
    BranchAddress: in std_logic_vector(31 downto 0);
    en: in std_logic;
    rst: in std_logic;
    clk: in std_logic;
    Instruction: out std_logic_vector(31 downto 0);
    NextAddress: out std_logic_vector(31 downto 0));
end component;
component MPG
    Port( 
    btn : in STD_LOGIC;     
    clk : in STD_LOGIC;     
    enable : out STD_LOGIC);
end component;
component SSD
    Port ( 
    clk : in std_logic;
    digits : in std_logic_vector(15 downto 0);
    an : out std_logic_vector(3 downto 0);
    cat : out std_logic_vector(6 downto 0)
    );
end component;
component UC
    Port(
    Instr : std_logic_vector(5 downto 0);
    RegDst : out std_logic;
    ExtOp : out std_logic;
    ALUSrc : out std_logic;
    Branch : out std_logic;
    Branch_gez : out std_logic;
    Jump : out std_logic;
    ALUOp : out std_logic_vector(1 downto 0);
    MemWrite : out std_logic;
    MemtoReg : out std_logic;
    RegWrite : out std_logic);
end component;
component ID
    Port(
    clk : in std_logic;
    RegWrite : in std_logic;
    Instr : in std_logic_vector(25 downto 0);
    EN : in std_logic;
    ExtOp : in std_logic;
    RD1 : out std_logic_vector(31 downto 0);
    RD2 : out std_logic_vector(31 downto 0);
    WD : in std_logic_vector(31 downto 0);
    ExtInm : out std_logic_vector(31 downto 0);
    func : out std_logic_vector(5 downto 0);
    sa : out std_logic_vector(4 downto 0);
    WA : in std_logic_vector(4 downto 0);
    rt : out std_logic_vector(4 downto 0);
    rd : out std_logic_vector(4 downto 0));
end component;
component EX
    Port(
    RD1 : in std_logic_vector(31 downto 0);
    ALUSrc : in std_logic;
    RD2 : in std_logic_vector(31 downto 0);
    ExtInm : in std_logic_vector(31 downto 0);
    sa : in std_logic_vector(4 downto 0);
    func : in std_logic_vector(5 downto 0);
    ALUOp : in std_logic_vector(1 downto 0);
    nextAddress : std_logic_vector(31 downto 0);
    gez : out std_logic;
    zero : out std_logic;
    ALURes : out std_logic_vector(31 downto 0);
    BranchAddress : out std_logic_vector(31 downto 0);
    rt : in std_logic_vector(4 downto 0);
    rd : in std_logic_vector(4 downto 0);
    RegDst : in std_logic;
    rWA : out std_logic_vector(4 downto 0));
end component;
component MEM
    Port(
    MemWrite : in std_logic;                     
    ALUResin : std_logic_vector(31 downto 0);    
    RD2 : in std_logic_vector(31 downto 0);      
    clk : in std_logic;                          
    en : in std_logic;                           
    MemData : out std_logic_vector(31 downto 0); 
    ALUResout : out std_logic_vector(31 downto 0)
    );
end component;
signal nr_cicli : std_logic_vector(15 downto 0);
signal en_IF_ID : std_logic;
signal d_IF_ID, q_IF_ID : std_logic_vector(63 downto 0);
signal d_ID_EX, q_ID_EX : std_logic_vector(163 downto 0);
signal target_ID, correct_address, redirect_address : std_logic_vector(31 downto 0);
signal is_branch_ID, prediction, taken_ID, predicted_EX : std_logic;
signal actual_taken, bp_update, mispredict, redirect_ID : std_logic;
signal flush_IF_ID, flush_ID_EX_all : std_logic;
signal d_EX_MEM, q_EX_MEM : std_logic_vector(107 downto 0);
signal d_MEM_WB, q_MEM_WB : std_logic_vector(70 downto 0);
signal enable_mpg : std_logic := '0';
signal JumpAddress : std_logic_vector(31 downto 0);
signal PcSrc : std_logic;
signal BranchAddress : std_logic_vector(31 downto 0);
signal InstructionIFetch : std_logic_vector(31 downto 0);
signal NextAddress : std_logic_vector(31 downto 0);
signal RegDst : std_logic;
signal ExtOp : std_logic;
signal ALUSrc : std_logic;
signal Branch : std_logic;
signal Branch_gez : std_logic;
signal Jump : std_logic;--+IFetch
signal ALUOp : std_logic_vector(1 downto 0);
signal MemWrite : std_logic;
signal MemtoReg : std_logic;
signal RegWrite : std_logic;
signal RD1 : std_logic_vector(31 downto 0);
signal RD2 : std_logic_vector(31 downto 0);
signal WD : std_logic_vector(31 downto 0);
signal ExtInm : std_logic_vector(31 downto 0);
signal func : std_logic_vector(5 downto 0);
signal sa : std_logic_vector(4 downto 0);
signal zero : std_logic;
signal gez : std_logic;
signal ALURes : std_logic_vector(31 downto 0);
signal MemData: std_logic_vector(31 downto 0);
signal ALUResout : std_logic_vector(31 downto 0);
signal output : std_logic_vector(15 downto 0);
signal mux : std_logic_vector(31 downto 0);
signal rd : std_logic_vector(4 downto 0);
signal rt : std_logic_vector(4 downto 0);
signal wa : std_logic_vector(4 downto 0);
signal rwa : std_logic_vector(4 downto 0);
signal digits : std_logic_vector(15 downto 0);
--Declaram Registrele Pipeline
--Instruction Fetch->Instruction Decoder
signal Instruction_IF_ID : std_logic_vector(31 downto 0);
signal nextAddress_IF_ID : std_logic_vector(31 downto 0);
--Instruction Decoder->Execute
signal RegDst_ID_EX : std_logic;
signal ALUSrc_ID_EX : std_logic;
signal Branch_ID_EX : std_logic;
signal Branch_gez_ID_EX : std_logic;
signal ALUOp_ID_EX : std_logic_vector(1 downto 0);
signal MemWrite_ID_EX : std_logic;
signal MemtoReg_ID_EX : std_logic;
signal RegWrite_ID_EX : std_logic;
signal RD1_ID_EX : std_logic_vector(31 downto 0);
signal RD2_ID_EX : std_logic_vector(31 downto 0);
signal ExtInm_ID_EX : std_logic_vector(31 downto 0);
signal func_ID_EX : std_logic_vector(5 downto 0);
signal sa_ID_EX : std_logic_vector(4 downto 0);
signal rd_ID_EX : std_logic_vector(4 downto 0);
signal rt_ID_EX : std_logic_vector(4 downto 0);
signal nextAddress_ID_EX : std_logic_vector(31 downto 0);
--Execute->Memory
signal Branch_EX_MEM : std_logic;
signal Branch_gez_EX_MEM : std_logic;
signal MemWrite_EX_MEM : std_logic;
signal MemtoReg_EX_MEM : std_logic;
signal RegWrite_EX_MEM : std_logic;
signal zero_EX_MEM : std_logic;
signal gez_EX_MEM : std_logic;
signal BranchAddress_EX_MEM : std_logic_vector(31 downto 0);
signal ALURes_EX_MEM : std_logic_vector(31 downto 0);
signal WA_EX_MEM : std_logic_vector(4 downto 0);
signal RD2_EX_MEM : std_logic_vector(31 downto 0);
--Memory->Write Back
signal MemtoReg_MEM_WB : std_logic;
signal RegWrite_MEM_WB : std_logic;
signal ALURes_MEM_WB : std_logic_vector(31 downto 0);
signal MemData_MEM_WB : std_logic_vector(31 downto 0);
signal WA_MEM_WB : std_logic_vector(4 downto 0);

signal rs_ID_EX : std_logic_vector(4 downto 0);
signal ForwardA, ForwardB : std_logic_vector(1 downto 0);
signal OperandA, OperandB : std_logic_vector(31 downto 0);
signal PCWrite, IF_ID_Write, ID_EX_Flush : std_logic;
signal UsesRs, UsesRt, en_PC : std_logic;

begin

UsesRs <= not Jump;
UsesRt <= RegDst or MemWrite or Branch;
en_PC <= enable_mpg and PCWrite;
HDU_inst: entity work.hazard_detection_unit port map(
    ID_EX_MemRead => MemtoReg_ID_EX, ID_EX_Rt => rt_ID_EX,
    IF_ID_Rs => Instruction_IF_ID(25 downto 21),
    IF_ID_Rt => Instruction_IF_ID(20 downto 16),
    IF_ID_UsesRs => UsesRs, IF_ID_UsesRt => UsesRt,
    PCWrite => PCWrite, IF_ID_Write => IF_ID_Write, ID_EX_Flush => ID_EX_Flush);

FWD_inst: entity work.forwarding_unit port map(
    ID_EX_Rs => rs_ID_EX, ID_EX_Rt => rt_ID_EX,
    EX_MEM_Rd => WA_EX_MEM, MEM_WB_Rd => WA_MEM_WB,
    EX_MEM_RegWrite => RegWrite_EX_MEM, MEM_WB_RegWrite => RegWrite_MEM_WB,
    ForwardA => ForwardA, ForwardB => ForwardB);
MUX_A: entity work.operand_mux port map(
    register_data => RD1_ID_EX, ex_mem_data => ALURes_EX_MEM, mem_wb_data => WD,
    select_source => ForwardA, result_data => OperandA);
MUX_B: entity work.operand_mux port map(
    register_data => RD2_ID_EX, ex_mem_data => ALURes_EX_MEM, mem_wb_data => WD,
    select_source => ForwardB, result_data => OperandB);

JumpAddress<=NextAddress_IF_ID(31 downto 28)&Instruction_IF_ID(25 downto 0)&"00";

IFetch_inst:
IFetch port map(
    clk => clk,
    rst => btn(1),
    en => en_PC,
    BranchAddress => correct_address,
    PcSrc => mispredict,
    JumpAddress => redirect_address,
    Jump => redirect_ID,
    Instruction => InstructionIFetch,
    NextAddress => NextAddress
);

MPG_inst: entity work.MPG generic map(CNT_BITS => MPG_BITS) port map(
    clk => clk,
    enable =>enable_mpg,
    btn => btn(0)
);
UC_inst: 
UC port map(
    Instr => Instruction_IF_ID(31 downto 26),
    RegDst => RegDst,
    ExtOp => ExtOp,
    ALUSrc => ALUSrc,
    Branch => Branch,
    Branch_gez => Branch_gez,
    Jump => Jump,
    ALUOp => ALUOp,
    MemWrite => MemWrite,
    MemtoReg => MemtoReg,
    RegWrite => RegWrite
);
ID_inst: ID port map(
    clk => clk,
    RegWrite => RegWrite_MEM_WB,
    Instr => Instruction_IF_ID(25 downto 0),
    EN => enable_mpg,
    ExtOp => ExtOp,
    RD1 => RD1,
    RD2 => RD2,
    WD => WD,
    ExtInm => ExtInm,
    func => func,
    sa => sa,
    rd=>rd,
    rt=>rt,
    wa=>wa_MEM_WB
);
EX_inst: EX port map(
    ALUSrc => ALUSrc_ID_EX,
    RD1=>OperandA,
    RD2=>OperandB,
    ExtInm=>ExtInm_ID_EX,
    func=>func_ID_EX,
    sa=>sa_ID_EX,
    ALUOp=>ALUOp_ID_EX,
    zero=>zero,
    gez=>gez,
    BranchAddress=>BranchAddress,
    ALURes=>ALURes,
    rd=>rd_ID_EX,
    rt=>rt_ID_EX,
    nextAddress=>nextAddress_ID_EX,
    rwa=>rwa,
    RegDst=>RegDst_ID_EX
);
MEM_inst: MEM port map(
    ALUResin=>ALURes_EX_MEM,
    EN=>enable_mpg,
    RD2=>RD2_EX_MEM,
    clk=>clk,
    MemWrite=>MemWrite_EX_MEM,
    ALUResout=>ALUResout,
    MemData=>MemData
);
--Write Back
process(ALURes_MEM_WB,MemData_MEM_WB,MemtoReg_MEM_WB)
begin
    if MemtoReg_MEM_WB='0' then
        WD<=ALURes_MEM_WB;
    else
        WD<=MemData_MEM_WB;
    end if;
end process;
process(sw(7 downto 5),InstructionIFetch,NextAddress,RD1,RD2,ExtInm,ALURes,
MemData,WD)
begin
    case sw(7 downto 5) is
        when "000" => mux <= InstructionIFetch;
        when "001" => mux <= nextAddress;
        when "010" => mux <= RD1;
        when "011" => mux <= RD2;
        when "100" => mux <= ExtInm;
        when "101" => mux <= ALURes;--EX
        when "110" => mux <= MemData;--MEM
        when "111" => mux <= WD;--ID
        when others => mux <= X"11111111";
    end case;
end process;
SSD_inst: entity work.SSD generic map(CNT_BITS => SSD_BITS) port map(clk,digits,an,cat);
digits <= nr_cicli when sw(14)='1' else
          mux(31 downto 16) when sw(8)='1' else mux(15 downto 0);
CNT_inst: entity work.cycle_counter port map(
    clk => clk, rst => btn(1), en => enable_mpg, stop => MemWrite_EX_MEM, count => nr_cicli);
--Leduri
led<=
"000"
&Branch_gez--ledul 12
&zero--ledul 11
&gez--ledul 10
&RegDst--ledul 9
&ExtOp--ledul 8
&ALUSrc--ledul 7
&Branch--ledul 6
&Jump--ledul 5
&ALUOp--ledurile 4 si 3
&MemWrite--ledul 2
&MemtoReg--ledul 1
&RegWrite;--ledul 0

BA_inst: entity work.branch_adder port map(
    next_address => nextAddress_IF_ID, ext_imm => ExtInm, branch_address => target_ID);
is_branch_ID <= Branch or Branch_gez;
BP_inst: entity work.branch_predictor port map(
    clk => clk, rst => btn(1), en => enable_mpg, dynamic_mode => sw(15),
    read_index => nextAddress_IF_ID(5 downto 2), predict_taken => prediction,
    update => bp_update, update_index => nextAddress_ID_EX(5 downto 2),
    actual_taken => actual_taken);
BC_inst: entity work.branch_control port map(
    jump_ID => Jump, is_branch_ID => is_branch_ID, prediction => prediction,
    jump_address => JumpAddress, target_ID => target_ID,
    beq_EX => Branch_ID_EX, bgez_EX => Branch_gez_ID_EX, zero => zero, gez => gez,
    predicted_EX => predicted_EX, target_EX => BranchAddress, next_EX => nextAddress_ID_EX,
    taken_ID => taken_ID, actual_taken => actual_taken, update => bp_update,
    mispredict => mispredict, correct_address => correct_address,
    redirect_ID => redirect_ID, redirect_address => redirect_address,
    flush_IF_ID => flush_IF_ID);
flush_ID_EX_all <= ID_EX_Flush or mispredict;

--atribuire registre pipeline
--IF/ID
d_IF_ID <= InstructionIFetch & NextAddress;
Instruction_IF_ID <= q_IF_ID(63 downto 32);
nextAddress_IF_ID <= q_IF_ID(31 downto 0);
en_IF_ID <= enable_mpg and IF_ID_Write;
IF_ID_REG: entity work.pipe_reg generic map(WIDTH => 64)
    port map(clk => clk, rst => btn(1), en => en_IF_ID, flush => flush_IF_ID, d => d_IF_ID, q => q_IF_ID);

--ID/EX
d_ID_EX <= taken_ID & RegDst & ALUSrc & Branch & Branch_gez & ALUOp & MemWrite & MemtoReg & RegWrite &
           RD1 & RD2 & ExtInm & func & sa & rd & rt &
           Instruction_IF_ID(25 downto 21) & nextAddress_IF_ID;
predicted_EX <= q_ID_EX(163);
RegDst_ID_EX      <= q_ID_EX(162);
ALUSrc_ID_EX      <= q_ID_EX(161);
Branch_ID_EX      <= q_ID_EX(160);
Branch_gez_ID_EX  <= q_ID_EX(159);
ALUOp_ID_EX       <= q_ID_EX(158 downto 157);
MemWrite_ID_EX    <= q_ID_EX(156);
MemtoReg_ID_EX    <= q_ID_EX(155);
RegWrite_ID_EX    <= q_ID_EX(154);
RD1_ID_EX         <= q_ID_EX(153 downto 122);
RD2_ID_EX         <= q_ID_EX(121 downto 90);
ExtInm_ID_EX      <= q_ID_EX(89 downto 58);
func_ID_EX        <= q_ID_EX(57 downto 52);
sa_ID_EX          <= q_ID_EX(51 downto 47);
rd_ID_EX          <= q_ID_EX(46 downto 42);
rt_ID_EX          <= q_ID_EX(41 downto 37);
rs_ID_EX          <= q_ID_EX(36 downto 32);
nextAddress_ID_EX <= q_ID_EX(31 downto 0);
ID_EX_REG: entity work.pipe_reg generic map(WIDTH => 164)
    port map(clk => clk, rst => btn(1), en => enable_mpg, flush => flush_ID_EX_all, d => d_ID_EX, q => q_ID_EX);

--EX/MEM
d_EX_MEM <= Branch_ID_EX & Branch_gez_ID_EX & MemWrite_ID_EX & MemtoReg_ID_EX & RegWrite_ID_EX &
            zero & gez & BranchAddress & ALURes & rwa & OperandB;
Branch_EX_MEM        <= q_EX_MEM(107);
Branch_gez_EX_MEM    <= q_EX_MEM(106);
MemWrite_EX_MEM      <= q_EX_MEM(105);
MemtoReg_EX_MEM      <= q_EX_MEM(104);
RegWrite_EX_MEM      <= q_EX_MEM(103);
zero_EX_MEM          <= q_EX_MEM(102);
gez_EX_MEM           <= q_EX_MEM(101);
BranchAddress_EX_MEM <= q_EX_MEM(100 downto 69);
ALURes_EX_MEM        <= q_EX_MEM(68 downto 37);
WA_EX_MEM            <= q_EX_MEM(36 downto 32);
RD2_EX_MEM           <= q_EX_MEM(31 downto 0);
EX_MEM_REG: entity work.pipe_reg generic map(WIDTH => 108)
    port map(clk => clk, rst => btn(1), en => enable_mpg, flush => '0', d => d_EX_MEM, q => q_EX_MEM);

--MEM/WB
d_MEM_WB <= MemtoReg_EX_MEM & RegWrite_EX_MEM & ALUResout & MemData & WA_EX_MEM;
MemtoReg_MEM_WB <= q_MEM_WB(70);
RegWrite_MEM_WB <= q_MEM_WB(69);
ALURes_MEM_WB   <= q_MEM_WB(68 downto 37);
MemData_MEM_WB  <= q_MEM_WB(36 downto 5);
WA_MEM_WB       <= q_MEM_WB(4 downto 0);
MEM_WB_REG: entity work.pipe_reg generic map(WIDTH => 71)
    port map(clk => clk, rst => btn(1), en => enable_mpg, flush => '0', d => d_MEM_WB, q => q_MEM_WB);
end Behavioral;

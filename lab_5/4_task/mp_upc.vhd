library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mp_upc is
    generic (
        AW        : natural := 3;
        VW        : natural := 3;
        PAUSE_CYC : natural := 1);
    port (
        clk, clr, x : in  std_logic;
        do          : out std_logic_vector(VW-1 downto 0));
end entity;

architecture beh of mp_upc is
    constant DW : natural := 1 + VW + 2*AW;
    subtype tword is std_logic_vector(DW-1 downto 0);
    subtype tadr  is std_logic_vector(AW-1 downto 0);
    type    trom  is array (0 to 2**AW-1) of tword;

    constant ROM : trom := (

    0 => '1' & "001" & "000" & "001", 
    1 => '0' & "010" & "001" & "010", 
    2 => '1' & "100" & "010" & "011",
    3 => '0' & "001" & "011" & "100",
    4 => '1' & "010" & "100" & "101",
    5 => '0' & "100" & "101" & "110",
    6 => '1' & "001" & "110" & "111",
    7 => '0' & "010" & "111" & "000"); 

    signal ar        : tadr := (others => '0'); 
    signal rom_o     : tword;
    alias  pce is rom_o(DW-1);
    alias  vvv is rom_o(DW-2 downto 2*AW);
    alias  aaa is rom_o(2*AW-1 downto AW);
    alias  bbb is rom_o(AW-1 downto 0);

    signal pc_next   : tadr;
    signal pcnt      : natural range 0 to PAUSE_CYC := 0;
    signal pause_end : std_logic;
    signal ar_ce     : std_logic; 
begin
   
    rom_o   <= ROM(to_integer(unsigned(ar)));
    pc_next <= bbb when x = '1' else aaa;

    pause_end <= '1' when pcnt = PAUSE_CYC else '0';
    ar_ce     <= pce or pause_end; 

    process (clk)
    begin
        if rising_edge(clk) then
            if clr = '1' then
                ar   <= (others => '0');
                pcnt <= 0;
            elsif ar_ce = '1' then
                ar   <= pc_next;
                pcnt <= 0;
            else
                pcnt <= pcnt + 1;
            end if;
        end if;
    end process;

    do <= vvv;
end;

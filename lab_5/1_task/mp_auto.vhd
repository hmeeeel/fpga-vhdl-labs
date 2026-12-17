library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_unsigned.all;

entity mp_auto is --4стр
generic (aw, dw : natural := 4);
port (
    clk, clr, ce : in std_logic;
    do : out std_logic_vector(dw-1 downto 0));
end;

architecture beh of mp_auto is

--0111, 1111, 1110, 1100, 1000, 0000, 0001, 0011,
--0111, 1111, 1110, 1100, 1000, 0000, 0001, 0011
-- 7    f       e   c       8   0       1   3

subtype tword is std_logic_vector (dw-1 downto 0);
subtype tadr is std_logic_vector(aw-1 downto 0);
type trom is array (0 to 2**aw-1) of tword;
constant rom : trom :=(
    0 => "0111", 1=> "1111", 2=>"1110", 3=>"1100", 4=>"1000", 5=>"0000", 6=>"0001",
    7=>"0011", 8 => "0111", 9=> "1111", 10=>"1110", 11=>"1100", 12=>"1000", 13=>"0000", 14=>"0001",
    15=>"0011");

signal rom_o, reg_o, pc, pc_next: tword;
signal rom_adr : tadr;

begin

pc_next <= pc + '1';
    process(clk)
    begin
        if rising_edge(clk) then
            if clr = '1' then pc <= (others => '0');
            elsif ce='1' then pc <= pc_next;
            end if;
        end if;
    end process;

    rom_o <= rom (to_integer(unsigned(pc)));

    process (clk)
    begin
        if rising_edge (clk) then
            if clr = '1' then reg_o <= (others => '0');
            elsif ce = '1' then reg_o <= rom_o;
            end if ;
        end if;

    end process;
    do <= reg_o;

end;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_unsigned.all;

entity mp_rev is
generic (aw, dw : natural := 4);
port(clr, ce, clk, dir : std_logic;
do : out std_logic_vector(dw-1 downto 0));
end;

architecture beh of mp_rev is
subtype tword is std_logic_vector (dw-1 downto 0 );
subtype tadr is std_logic_vector(aw-1 downto 0);
type trom is array (0 to 2**aw-1) of tword;
constant rom : trom :=(
    0 => "0111", 1=> "1111", 2=>"1110", 3=>"1100", 4=>"1000", 5=>"0000", 6=>"0001",
    7=>"0011", 8 => "0111", 9=> "1111", 10=>"1110", 11=>"1100", 12=>"1000", 13=>"0000", 14=>"0001",
    15=>"0011");
signal rom_o, reg_o : tword;
signal pc_cur, pc_next, pc_add, pc_sub, pc : tadr;
begin

pc_add <= pc_cur +'1';
pc_sub <= pc_cur-'1';

pc_next <= pc_add when dir='1' else pc_sub;

process (clk)
begin
if rising_edge (clk) then
    if clr = '1' then pc_cur <= (others => '0');
    elsif ce='1' then pc_cur <= pc_next;
    end if; 
end if;
end process;

rom_o <= ROM(to_integer(unsigned(pc_cur)));

    process (CLK)
    begin

        if rising_edge(CLK) then
           if CLR = '1' then
            reg_o <= (others => '0');

            elsif CE = '1' then
                reg_o <= rom_o;
            end if;
        end if;
    end process;

    DO <= reg_o;

end;

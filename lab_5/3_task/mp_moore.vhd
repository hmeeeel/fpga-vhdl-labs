library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_unsigned.all;

entity mp_moore is
generic ( aw : natural := 3;
        dw : natural := 9);
port (x, clr, clk, ce : in std_logic;
do : out std_logic_vector(dw-2*aw-1 downto 0)); -- dw-2aw

end;

-- out = one-hot(addr mod 3); - выходные значения vvv равны one-hot 
-- X='0' -> addr (пауза), - когда 0, то вып-ся текущая микроиснтрукция
-- X='1' -> addr+1 (mod 8) - следующей выполнится микрокоманда с адресом на единицу больше

architecture beh of mp_moore is
subtype tword is std_logic_vector(dw-1 downto 0); -- 3 downto 0
subtype tadr is std_logic_vector(aw-1 downto 0 );
type trom is array (0 to 2**aw-1) of tword;
--счётчик с разрешением x
    constant ROM : trom := (
        0 => "001" & "000" & "001",
        1 => "010" & "001" & "010",
        2 => "100" & "010" & "011",
        3 => "001" & "011" & "100",
        4 => "010" & "100" & "101",
        5 => "100" & "101" & "110",
        6 => "001" & "110" & "111",
        7 => "010" & "111" & "000" );
signal rom_o : tword;
signal pc_cur, pc_next : tadr;

alias vvv is rom_o(dw-1 downto 2*aw); -- dw-2aw
alias aaa is rom_o(2*aw-1 downto aw); -- 2*4-1 downto 4 7 downto 4
alias bbb is rom_o(aw-1 downto 0);
begin
 rom_o <= rom (to_integer (unsigned(pc_cur)));
 pc_next <= bbb when x = '1' else aaa;

 process(clk)
 begin
 if rising_edge (clk) then
    if clr = '1' then pc_cur <= (others => '0');
    elsif ce='1' then pc_cur <= pc_next;
    end if;
end if;
 end process;

    DO <= vvv;
end;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mp_fsm_reader is
    generic (
        aw      : natural := 3;
        dw      : natural := 11;
        N_BYTES : natural := 1024); -- 8192 ячейки / 8
    port (clk, start, fifo_full : in  std_logic;   -- start: импульс запуска кадра
        addr : out unsigned(aw*3 downto 0);
        fifo_wr, busy, done  : out std_logic);
end entity;

architecture beh of mp_fsm_reader is
subtype taddr is std_logic_vector( aw-1 downto 0 );
subtype tword is std_logic_vector( dw - 1 downto 0 ); -- 5+6 -1
type trom is array ( 0 to 2**aw - 1 ) of tword;

    constant ROM : trom := (
        0 => "10000" & "001" & "000",   -- clr=1:     ждём start
        1 => "01000" & "010" & "001",   -- wait_en=1: 8 тактов
        2 => "00100" & "011" & "010",   -- wr=1:      FIFO
        3 => "00010" & "100" & "001",   -- inc=1:     след адрес
        4 => "00001" & "000" & "000",   -- done=1:    1 такт, затем в состояние 0
        others => "00000" & "000" & "000" );

signal rom_out : tword;
signal cur_adr : taddr := ( others => '0' );
signal nxt_adr : taddr;

alias ctrl : std_logic_vector(4 downto 0) is rom_out( dw-1 downto 2*aw );
alias clr     is ctrl(4);
alias wait_en is ctrl(3);
alias wr      is ctrl(2);
alias inc     is ctrl(1);
alias done_r  is ctrl(0);

alias aaa is rom_out( 2*aw - 1 downto aw );
alias bbb is rom_out( aw - 1 downto 0 );

signal cond : std_logic;
signal waited, last, not_full : std_logic;

signal wait_cnt : unsigned(7 downto 0) := (others => '0');
signal addr_cnt : unsigned(aw*3 downto 0) := (others => '0');

begin
    rom_out <= ROM(to_integer(unsigned( cur_adr )));
    waited   <= '1' when wait_cnt = 7 else '0';
    last     <= '1' when addr_cnt = N_BYTES - 1 else '0';
    not_full <= not fifo_full;
    
    cond <= start    when cur_adr = "000" else
            waited   when cur_adr = "001" else
            not_full when cur_adr = "010" else
            last     when cur_adr = "011" else
            '1';

    nxt_adr <= aaa when cond = '1' else bbb;

    PREG: process( clk )
    begin
        if rising_edge(clk) then
            cur_adr <= nxt_adr;

            if wait_en = '1' and waited = '0' then wait_cnt <= wait_cnt + 1;
            else wait_cnt <= (others => '0');
            end if;

            if clr = '1' then addr_cnt <= (others => '0');
            elsif inc = '1' and last = '0' then addr_cnt <= addr_cnt + 1;
            end if;
        end if;
    end process PREG;

    addr    <= addr_cnt;
    fifo_wr <= wr and not_full;
    busy    <= wait_en or wr or inc;
    done    <= done_r;
end;

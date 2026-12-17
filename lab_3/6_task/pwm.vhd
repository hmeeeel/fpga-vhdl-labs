library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pwm is 
    generic (cnt_width : natural := 8); -- p = 256
    port (
        CLK, EN, CLR : in std_logic;
        Fill : in  std_logic_vector(CNT_WIDTH - 1 downto 0);
        q : out std_logic
    );
end;

--пример с лабы счетчик до 3
--2^cnt -1 = 3 это максим значение
--cnt = 2 =     10 fill
--2*2=4 период и четрые старых дали новый P
--1/v = период new период = 2^cnt*Pclk

architecture struct of pwm is 
    signal cur_cnt, nxt_cnt : natural range 0 to 2**cnt_width - 1;
    signal t : std_logic;
begin 

    p1: process(CLK)
    begin 
        if rising_edge(CLK) then
            if CLR = '1' then cur_cnt <= 0;
            else cur_cnt <= nxt_cnt;
            end if;
         end if;
    end process;
    
    p2: process (cur_cnt, en)
    begin
        if EN = '1' then 
            if 2**cnt_width -1 = cur_cnt then nxt_cnt <= 0;
            else nxt_cnt <= cur_cnt + 1;
            end if;
        else nxt_cnt <= cur_cnt;
        end if;
    end process;
    
    p3: process (cur_cnt, fill, en)
    begin
        if EN = '0' then t <= '0';
        elsif cur_cnt < to_integer(unsigned(FILL)) then t <= '1';
        else t <= '0';
        end if;
    end process;
    
    Q <= t;
end;
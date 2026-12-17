library ieee;
use ieee.std_logic_1164.all;

entity us_reg is 
generic (n : integer:= 4);
port (mode: in std_logic_vector (1 downto 0);
      clk, sil, sir : in std_logic; -- 0
      pi : in std_logic_vector (n-1 downto 0);
      po : out std_logic_vector(n-1 downto 0)
);
end;

architecture beh of us_reg is
signal cur_state, nxt_state : std_logic_vector (n-1 downto 0);
begin

-- tx = загрузить + сдвиг + хранение
-- rx = сдвиг + хранение
    process(mode, sil, sir, pi, cur_state)
    begin
    
        if mode = "01" then nxt_state <= sir & cur_state(n-1 downto 1); -- вправо
       -- elsif mode = "10" then nxt_state <= cur_state(n-2 downto 0) & sil; -- влево
        elsif mode = "11" then nxt_state <= pi; -- загрузка
        else nxt_state <= cur_state; -- хранение
        end if;
    end process;
    
    process (clk)
    begin
        if rising_edge(clk) then cur_state <= nxt_state;
        end if;
    end process;
    
    po <= cur_state;
end;
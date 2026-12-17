library ieee;
use ieee.std_logic_1164.all;

entity fdce is
    port (
        D, CLR, LD, clk_i : in std_logic;
        Q : out std_logic
    );
end;

architecture beh of fdce is
begin
    process (CLR, clk_i)
    begin
        if CLR = '1' then Q <= '0';
            elsif rising_edge (clk_i) then
                if LD = '1' then Q <= D;
                end if;
        end if;
    end process;
end;

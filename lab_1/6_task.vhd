library ieee;
use ieee.std_logic_1164.all;

entity top is
    port (
        led_o : out std_logic_vector(15 downto 8);
        sw_i : in std_logic_vector (3 downto 0)
    );
end;

architecture behavior of top is 
    signal sel : std_logic_vector (3 downto 0);
begin
    sel <= sw_i;
    with sel select
    led_o (15 downto 12) <= "0011" when "0000",
         "0100" when "0001",
         "0101" when "0010",
         "0110" when "0011",
         "0111" when "0100",
         "1000" when "0101",
         "1001" when "0110",
         "1010" when "1000",
         "1011" when "1001",
         "1100" when "1010",
         "0000" when others;
         
    --led_o(11) <= sw_i(3) or (sw_i(2) and sw_i(0)) or (sw_i(2) and sw_i(1));
    --led_o(10) <= ((not sw_i(3)) and (not sw_i(2)) and sw_i(0)) or ((not sw_i(3) and (not sw_i(2)) and sw_i(1))) or ((not sw_i(1)) and (not sw_i(0)) and sw_i(2)) or ((not sw_i(2) and sw_i(1) and (not sw_i(0))));
    --led_o(9) <= ((not sw_i(1)) and (not sw_i(0))) or (sw_i(1) and sw_i(0)) or (sw_i(3) and (not sw_i(1)));          
    --led_o(8) <= (not sw_i(3) and (not sw_i(0))) or (sw_i(3) and (not sw_i(2)) and sw_i(0));            
end;

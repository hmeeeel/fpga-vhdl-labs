library ieee;
use ieee.std_logic_1164.all;

entity top is
    port (
        sw_i : in std_logic_vector (15 downto 14);
        led_o : out std_logic_vector (1 downto 0));
    end;
    
architecture beh of top is 
    signal s0, s1 : std_logic;
    attribute dont_touch : string;
    attribute dont_touch of s0, s1 : signal is "true";

begin
    s0<= sw_i(15) nand s1 after 5 ns;
    s1 <= sw_i(14) nand s0 after 5 ns;
    led_o(1) <= s1;
    led_o(0) <= s0;
end;


library ieee;
use ieee.std_logic_1164.all;

entity top is
    port(
        led_o : out std_logic_vector (12 downto 3);
        sw_i : in std_logic_vector (12 downto 3) 
    );
end;

architecture behavior of top is
begin
    led_o <= sw_i;
end;

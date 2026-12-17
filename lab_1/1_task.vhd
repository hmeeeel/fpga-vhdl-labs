library ieee;
use ieee.std_logic_1164.all;

entity top is
    port (
        led_0_o, led_1_o, led_2_o, led_3_o : out std_logic;
        led_4_o, led_5_o, led_6_o, led_7_o : out std_logic;
        led_8_o, led_9_o, led_10_o, led_11_o : out std_logic;
        led_12_o, led_13_o, led_14_o, led_15_o : out std_logic
    );
end;

-- K = 2B4C = 0010 1011 0100 11O0
architecture behuvior of top is
    constant zero : std_logic := '0';
    constant one : std_logic := '1';
begin
    led_15_o <= zero;
    led_14_o <= zero;
    led_13_o <= one;
    led_12_o <= zero;
    
    led_11_o <= one;
    led_10_o <= zero;
    led_9_o <= one;
    led_8_o <= one;
    
    led_7_o <= zero;
    led_6_o <= one;
    led_5_o <= zero;
    led_4_o <= zero;
    
    led_3_o <= one;
    led_2_o <= one;
    led_1_o <= zero;
    led_0_o <= zero;
end;

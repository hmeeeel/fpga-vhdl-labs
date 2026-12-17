library ieee;
use ieee.std_logic_1164.all;

entity top is 
    port (
        sw_i : in std_logic_vector (15 downto 8);
        led_o : out std_logic_vector (15 downto 0)
    );
end;

-- I = 68 = 0110 1000
-- xor      1101 0110 sw 13 6
-- J = BE = 1011 1110 
architecture behavior of top is
    constant s_e : std_logic_vector (15 downto 8) := x"68";
    constant b_e : std_logic_vector (15 downto 8) := x"be";
    constant sw : std_logic_vector (15 downto 8) := b"11010110";

begin
    led_o (15 downto 8) <= sw_i xor s_e;
    
    --led_o (7 downto 0) <= (sw_i and (not sw_i)) or b_e;
end;
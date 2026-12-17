library ieee;
use ieee.std_logic_1164.all;

entity top is
    port (
        led_o : out std_logic_vector (15 downto 0)
    );
end;

architecture struct of top is
    signal s0, s1 : std_logic_vector(15 downto 0);
    attribute dont_touch : string;
    attribute dont_touch of s0, s1 : signal is "true";
begin
    gen_1: for i in 0 to 15 generate
        s0(i) <= not s1(i);
        s1(i) <= not s0(i);
    end generate;
    
    led_o <= s0;
end;


-- set_property ALLOW_COMBINATORIAL_LOOPS TRUE [get_nets {s0[0] s0[1] s0[2] s0[3] s0[4] s0[5] s0[6] s0[7] s0[8] s0[9] s0[10] s0[11] s0[12] s0[13] s0[14] s0[15]}]
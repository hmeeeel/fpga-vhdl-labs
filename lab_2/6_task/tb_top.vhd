library ieee;
use ieee.std_logic_1164.all;

entity testbench is
end;

architecture struct of testbench is 
component top 
    port (
        sw_i : in std_logic_vector (15 downto 14); 
        led_o : out std_logic_vector(1 downto 0));
    end component;

    signal sw :  std_logic_vector(15 downto 14); 
    signal led :  std_logic_vector(1 downto 0); 
    constant T : time := 10ns;
begin

    uut : top port map (sw_i => sw, led_o => led);
    sim : process
    begin
    wait for 2*t;
        sw <= "10"; wait for 10*t;
        sw <= "11"; wait for 10*t;
        sw <= "01"; wait for 10*t;
        sw <= "11"; wait for 10*t;
        sw <= "00"; wait for 10*t;
        sw <= "11"; wait for 10*t;
        sw <= "10"; wait for 10*t;
        report "end" severity failure;
    end process;

end;

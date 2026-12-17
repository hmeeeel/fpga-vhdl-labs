library ieee;
use ieee.std_logic_1164.all;

entity tb_top is
end;

architecture behavior of tb_top is
component top 
    port(
        sw_i : in std_logic_vector(3 downto 0);
        led_o : out std_logic_vector(15 downto 12)
    );
end component;

    signal sw_i : std_logic_vector(3 downto 0);
    signal led_o : std_logic_vector(15 downto 12);
    constant T : time := 10 ns;
begin

    UUT : top port map (sw_i => sw_i, led_o => led_o);
    Sim : process
    begin
        wait for 2*t;
        sw_i <= "0000"; wait for 10*t;
        assert led_o = "0001" report "0000 failed.";
        sw_i <= "0001"; wait for 10*t;
        sw_i <= "0010"; wait for 10*t;
        sw_i <= "0011"; wait for 10*t;
        sw_i <= "0100"; wait for 10*t;
        sw_i <= "0101"; wait for 10*t;
        sw_i <= "0110"; wait for 10*t;
        sw_i <= "1000"; wait for 10*t;
        sw_i <= "1001"; wait for 10*t;
        sw_i <= "1010"; wait for 10*t;

        sw_i <= "0000"; wait for 50 ns;
        sw_i <= "0001"; wait for 1 ns;
        sw_i <= "0000"; wait for 50 ns;

        sw_i <= "0001"; wait for 2 ns;
        sw_i <= "0000"; wait for 50 ns;

        sw_i <= "0001"; wait for 3 ns;
        sw_i <= "0000"; wait for 50 ns;
        report "end" severity failure;
    end process;
end;



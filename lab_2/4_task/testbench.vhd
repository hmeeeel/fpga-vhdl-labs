library ieee;
use ieee.std_logic_1164.all;

entity testbench is
end;

architecture struct of testbench is 
    component top -- то что тестируем
    port (
        sw_i : in std_logic_vector (15 downto 10); -- A - 15 downto 13  B - 12 downto 10
        led_o : out std_logic_vector(15 downto 13)
    );
    end component;

    signal sw :  std_logic_vector(15 downto 10);
    signal led :  std_logic_vector(15 downto 13);
    constant T : time := 10ns;
begin

    uut : top port map (sw_i => sw, led_o => led);
    sim : process
    begin
        wait for 2*t;

        --led_o (15) <= gt_0; --a > b
        --led_o (14) <= lt_0;--a < b
        --led_o (13) <= eq_0;

        sw <= "000" & "001"; wait for 10*t; -- 2
        assert led <= "010" report "b > a";
        sw <= "111" & "001"; wait for 10*t; -- 1
        sw <= "000" & "000"; wait for 10*t; -- 3
        sw <= "000" & "001"; wait for 10*t; -- 2
        report "end" severity failure;
    end process;

end;

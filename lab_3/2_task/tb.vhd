library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb is
end tb;

architecture Behavioral of tb is
    signal d, clk, clr: std_logic := '0';
    signal led : std_logic_vector (1 downto 0);
    component top 
    port (
        --D, CLK, CLR : in std_logic;
        --Q : out std_logic
        sw_i : in std_logic_vector (15 downto 14);
        clk_i : in std_logic;
        led_o : out std_logic_vector (1 downto 0));
    end component;
constant T : time := 10 ns;

begin

    uut : top port map (sw_i(15)=> d, sw_i(14)=> clr, clk_i => clk, led_o => led);
    CLK <= not CLK after T / 2;
    sim : process
    begin
        clr <= '0'; d <= '1'; wait for 7 ns;
        d <= '0'; wait for 10 ns;
        d <= '1'; wait for 7 ns;
        d <= '0'; wait for 3 ns;
        d <= '1'; wait for 6 ns;
        clr <= '1'; d <='1'; wait for 11 ns;
        clr <= '0'; d <= '1'; wait for 10 ns;

        report "end" severity failure;
    end process;


end Behavioral;

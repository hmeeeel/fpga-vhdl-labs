library ieee;
use ieee.std_logic_1164.all;

entity top_work is
    port (
        clk_i : in  std_logic;
        sw_i  : in  std_logic_vector(15 downto 14);
        led_o : out std_logic
    );
end;

architecture Behavioral of top_work is
    component top is 
        generic (K : natural := 10);
        port (
            CLK, RST, EN : in  std_logic;
            Q : out std_logic
        );
    end component;

begin
    uut : top generic map (K => 50000000)
              port map (CLK => clk_i, RST => sw_i(15), EN => sw_i(14), Q => led_o);
end;

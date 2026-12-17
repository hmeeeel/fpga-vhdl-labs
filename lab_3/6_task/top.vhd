library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top is
    port (
        clk_i : in  std_logic; 
        sw_i  : in  std_logic_vector(15 downto 0);
        led_o : out std_logic_vector(15 downto 0)
    );
end;

architecture beh of top is
    
    component clk_divider is
        generic (K : natural := 10);
        port (
            CLK : in  std_logic;
            RST : in  std_logic;
            EN  : in  std_logic;
            Q   : out std_logic
        );
    end component;
    
    component pwm is 
        generic (cnt_width : natural := 8);
        port (
            CLK, EN, CLR : in std_logic;
            Fill : in  std_logic_vector(CNT_WIDTH - 1 downto 0);
            q : out std_logic
        );
    end component;
    
    signal clk_divided : std_logic;
    
begin
    
    divider : clk_divider
        generic map (K => 500) --200к
        port map (
            CLK => clk_i,
            RST => sw_i(15),
            EN  => '1',
            Q   => clk_divided
        );
    
    pwm_i : pwm 
        generic map (cnt_width => 8) -- f_clk_divided (полу)/ 2^cnt_width
        port map (
            CLK  => clk_divided,
            CLR  => sw_i(15),
            EN   => sw_i(14),
            FILL => sw_i(8 downto 1),
            Q    => led_o(0)
        );
    
    led_o(15) <= sw_i(15);
    led_o(14) <= sw_i(14);
    led_o(8 downto 1) <= sw_i(8 downto 1);
    led_o(13 downto 9) <= (others => '0');
    
end beh;
library ieee;
use ieee.std_logic_1164.all;

entity top is
    port (
        clk_i : in  std_logic;
        sw_i : in  std_logic_vector(15 downto 0);
        led_o : out std_logic_vector(15 downto 0));
    end;

architecture beh of top is
    component freq_4  is 
        generic (K : natural := 10);
        port (
            CLK, RST, EN : in  std_logic;
            Q : out std_logic);
    end component;

    component lfsr_g is 
        generic (
            POLY: std_logic_vector := x"8E";
            N: natural := 8);
        port (
            CLK, CLR, EN  : in  std_logic;
            Din  : in  std_logic_vector (N-1 downto 0);
            Dout : out std_logic_vector (N-1 downto 0)
        );
    end component;

    signal clk_slow : std_logic;
    
begin
    --Количество триггеров = количество бит для хранения числа K. N = log2 K = 26,57
    div : freq_4 generic map (K => 100000000) port map (CLK => clk_i, RST => '0', EN  => '1', Q => clk_slow);

    reg : lfsr_g 
        generic map (N => 8)
        port map (
            CLK  => clk_slow,
            CLR  => sw_i(15),
            EN   => sw_i(14),
            Din  => sw_i(7 downto 0),
            Dout => led_o(7 downto 0)
        );
    
    led_o(8)  <= clk_slow;
    led_o(9)  <= sw_i(14);  -- EN
    led_o(10) <= sw_i(15);  -- CLR
    led_o(15 downto 11) <= (others => '0');

end;
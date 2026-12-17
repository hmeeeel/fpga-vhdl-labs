
library ieee;
use ieee.std_logic_1164.all;
-- [get_ports btnC] 0 
--[get_ports btnU] 1
-- [get_ports btnL] 2
--[get_ports btnR] 3
--[get_ports btnD] 4
entity top is
    port (
        clk_i        : in  std_logic;                   
        btn_i        : in  std_logic_vector(4 downto 0); 
        led_o        : out std_logic_vector(2 downto 0));
end;

architecture beh of top is

    component deadlock is
        generic (
            SEC_DIV   : natural := 100_000_000;
            BLINK_DIV : natural := 50_000_000
        );
        Port (
            CLK          : in  std_logic;
            RST          : in  std_logic;
            BTN          : in  std_logic_vector(2 downto 0);
            ADMIN_UNLOCK : in  std_logic;
            LED_GREEN    : out std_logic;
            LED_RED      : out std_logic;
            LED_BLUE     : out std_logic);
    end component;

begin

    dl_inst : deadlock
        generic map (
            SEC_DIV   => 100_000_000,
            BLINK_DIV => 50_000_000
        )
        port map (
            CLK          => clk_i,
            RST          => btn_i(0),
            ADMIN_UNLOCK => btn_i(1),
            BTN          => btn_i(4 downto 2),

            LED_RED      => led_o(0),
            LED_GREEN    => led_o(1),
            LED_BLUE     => led_o(2)
        );

end;
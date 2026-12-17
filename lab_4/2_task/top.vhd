library ieee;
use ieee.std_logic_1164.all;

entity top is
    port (
        clk_i  : in  std_logic;
        sw_i   : in  std_logic_vector(3 downto 0);   -- sw_i(1)=MODE, sw_i(0)=CAR_SENSOR btn_i(1)=RST, btn_i(0)=MANUAL_NEXT
        led_o  : out std_logic_vector(5 downto 0));  -- 6 сигналов светофора
end;

architecture beh of top is

    component traffic_light_0 is
        generic (
            SEC_DIV   : natural := 100_000_000;
            BLINK_DIV : natural := 50_000_000
        );
        port (
            CLK          : in  std_logic;
            RST          : in  std_logic;
            MODE         : in  std_logic;
            CAR_SENSOR   : in  std_logic;
            MANUAL_NEXT  : in  std_logic;

            MAIN_RED     : out std_logic;
            MAIN_YELLOW  : out std_logic;
            MAIN_GREEN   : out std_logic;
            SEC_RED      : out std_logic;
            SEC_YELLOW   : out std_logic;
            SEC_GREEN    : out std_logic);
    end component;

begin

    tlc_inst : traffic_light_0
        generic map (
            SEC_DIV   => 100_000_000,
            BLINK_DIV => 50_000_000
        )
        port map (
            CLK         => clk_i,
            RST         => sw_i(2),
            MODE        => sw_i(1),
            CAR_SENSOR  => sw_i(0),
            MANUAL_NEXT => sw_i(3),

            MAIN_RED    => led_o(0),
            MAIN_YELLOW => led_o(1),
            MAIN_GREEN  => led_o(2),
            SEC_RED     => led_o(3),
            SEC_YELLOW  => led_o(4),
            SEC_GREEN   => led_o(5)
        );

end;
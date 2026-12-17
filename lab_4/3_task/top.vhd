library ieee;
use ieee.std_logic_1164.all;

entity top is
    port (
        clk_i  : in  std_logic;
        sw_i : in  std_logic_vector(15 downto 4);
        led_o : out std_logic_vector(3 downto 0));
    end;

architecture beh of top is

        component lift  is
        generic (N : natural := 4);
        port (
        CLK                : in  std_logic;
        RST                : in  std_logic;
        CALL               : in  std_logic_vector(n downto 1);
        FLOOR_SENSOR       : in  std_logic_vector(n downto 1);
        DOOR_OPEN_SENSOR   : in  std_logic;
        DOOR_CLOSED_SENSOR : in  std_logic;
        TIMEOUT            : in  std_logic;
        MOTOR_UP           : out std_logic;
        MOTOR_DOWN         : out std_logic;
        DOOR_OPEN_CMD      : out std_logic;
        DOOR_CLOSE_CMD     : out std_logic
    );
    end component;

      
begin
    lift_inst : lift generic map (N => 4)
    port map (
        CLK => clk_i,
        RST => sw_i(15),
        CALL  => sw_i(14 downto 11),
        FLOOR_SENSOR => sw_i(10 downto 7),
        DOOR_OPEN_SENSOR => sw_i(6),
        DOOR_CLOSED_SENSOR => sw_i(5),
        TIMEOUT => sw_i(4),
        MOTOR_UP  => led_o(3),
        MOTOR_DOWN   => led_o(2),
        DOOR_OPEN_CMD   => led_o(1),
        DOOR_CLOSE_CMD   => led_o(0));  

   
end;

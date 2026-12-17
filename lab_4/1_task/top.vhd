library ieee;
use ieee.std_logic_1164.all;

entity top is
    port (
        clk_i  : in  std_logic;
        sw_i : in  std_logic_vector(15 downto 14);
        led_o : out std_logic_vector(8 downto 0));
    end;

architecture beh of top is
    signal clk_slow : std_logic;
    signal q_reg, tick_pulse : std_logic := '0';
    signal fsm_en : std_logic;

        component freq  is
        generic (K : natural := 10);
        port (
            CLK, RST, EN : in  std_logic;
            Q : out std_logic);
    end component;

       component fsm_0 is
    port (
        CLK : in  std_logic;
        RST : in  std_logic;
        EN  : in  std_logic;
        Q   : out std_logic_vector(3 downto 0)
    );
    end component;
    
           component fsm_1 is
    port (
        CLK : in  std_logic;
        RST : in  std_logic;
        EN  : in  std_logic;
        Q   : out std_logic_vector(3 downto 0)
    );
    end component;

begin
    div_inst : freq
        generic map (K => 100000000)
        port map (CLK => clk_i, RST => sw_i(15), EN => '1', Q => clk_slow);


    fsm_00 : fsm_0
        port map (
            CLK => clk_slow,
            RST => sw_i(15),
            EN  => sw_i(14),
            Q   => led_o(3 downto 0)
        );
        
end;
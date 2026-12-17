library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top is
    port (clk: in  std_logic;  
          sw_i : in  std_logic_vector(15 downto 13);
          led_o : out std_logic_vector(3 downto 0));
end;

architecture beh of top is
    constant K_DIV : unsigned(31 downto 0) := x"02FAF080"; -- 2 Гц
    signal clk_slow : std_logic;
begin
    u_div : entity work.freq
        generic map (K => K_DIV)
        port map (CLK => CLK, RST => '0', EN => '1', Q => clk_slow);

    u_mpa : entity work.mp_rev
        generic map (aw => 4, dw => 4)
        port map (clk => clk_slow,
                  clr => SW_i(15),
                  ce  => SW_i(14),
                  dir => SW_i(13),
                  do  => LED_o(3 downto 0));
end;
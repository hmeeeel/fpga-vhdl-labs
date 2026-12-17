library ieee;
use ieee.std_logic_1164.all;

entity top is 
port (
    --D, CLK, CLR : in std_logic;
    --Q : out std_logic
    sw_i : in std_logic_vector (15 downto 14);
    clk_i : in std_logic;
    led_o : out std_logic_vector (1 downto 0)
);
end;

architecture beh of top is 
    signal D, CLK, CLR, Q, clk_slow : std_logic;
    component dop_clk is 
        generic (
        K : natural := 2
    );
    port (
        CLK : in  std_logic;
        RST : in  std_logic;
        EN  : in  std_logic;
        Q   : out std_logic
    );
end component;
begin


   -- div : dop_clk generic map (K => 2000000) port map (CLK => clk_i, RST => '0', EN => '1', Q => clk_slow);
    d <= sw_i (15);
    clr <= sw_i(14);
    --clk <= clk_slow;
    clk<= clk_i;
    process (CLR, CLK)
    begin
        if CLR = '1' then Q <= '0';
            elsif rising_edge (CLK) then Q <= D;
        end if;
    end process;
    
    led_o(0) <= q;
    led_o(1) <= not q;
end;
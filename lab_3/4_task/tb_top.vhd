library ieee;
use ieee.std_logic_1164.all;

entity tb_top is
end tb_top;

architecture sim of tb_top is
    constant CLK_PERIOD : time := 10 ns;

    signal clk : std_logic := '0';
    signal rst : std_logic := '0';
    signal en  : std_logic := '0';

    signal q4   : std_logic;
    signal q10  : std_logic;
    signal q100 : std_logic;
    
    
    component top is
        generic (
        K : natural := 10
    );
    port (
        CLK : in  std_logic;
        RST : in  std_logic;
        EN  : in  std_logic;
        Q   : out std_logic
    );
end component;
begin

    clk <= not clk after CLK_PERIOD / 2;

    uut_k4 : top generic map (K => 4)
                 port map (CLK => clk, RST => rst, EN => en, Q => q4);

    uut_k10 : top generic map (K => 10)
                  port map (CLK => clk, RST => rst, EN => en, Q => q10);

    uut_k100 : top generic map (K => 100)
                   port map (CLK => clk, RST => rst, EN => en, Q => q100);

    stimulus : process
    begin
        rst <= '1';
        en  <= '0';
        wait for 30 ns;

        rst <= '0';
        en  <= '1';
        wait for 2000 ns;

        en <= '0';
        wait for 100 ns;

        en <= '1';
        wait for 1000 ns;

        rst <= '1';
        wait for 20 ns;
        rst <= '0';

        wait for 1000 ns;

        report "end" severity failure;
    end process;

end sim;
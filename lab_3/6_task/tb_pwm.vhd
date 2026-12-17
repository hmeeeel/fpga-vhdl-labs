library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.numeric_std.all;

entity tb_pwm is
end tb_pwm;

architecture Behavioral of tb_pwm is
    component pwm is
        generic (cnt_width : natural := 8);
        port (
            CLK, EN, CLR : in std_logic;
            Fill : in  std_logic_vector(CNT_WIDTH - 1 downto 0);
            q : out std_logic
        );
    end component;

    constant cnt_width : natural := 8;
    signal CLK, CLR, EN : std_logic := '0';
    signal Fill : std_logic_vector(CNT_WIDTH - 1 downto 0):= (others => '0');
    signal Q : std_logic;

    constant HPeriod : time := 5 ns;
    constant Period  : time := 2 * HPeriod;
    constant CYCLES  : natural := 256;
begin
    CLK <= not CLK after HPeriod;
    
    UUT : pwm 
        generic map (cnt_width => cnt_width)
        port map (CLK => CLK, CLR => CLR, EN => EN, FILL => FILL, Q => Q);

    Main : process
    begin
    
        CLR  <= '1';
        EN   <= '0';
        FILL <= x"00";
        wait for 5 * Period;
        CLR <= '0';
        wait for 5 * Period;
        
        FILL <= x"00";
        EN   <= '1';
        wait for 3 * CYCLES * Period;
        EN   <= '0';
        wait for 2 * Period;


        FILL <= x"40";  -- 64
        EN   <= '1';
        wait for 3 * CYCLES * Period;
        EN   <= '0';
        wait for 2 * Period;
        
        FILL <= x"80";  -- 128 
        EN   <= '1';
        wait for 3 * CYCLES * Period;
        EN   <= '0';
        wait for 2 * Period;
        
        FILL <= x"C0";  -- 192 
        EN   <= '1';
        wait for 3 * CYCLES * Period;
        EN   <= '0';
        wait for 2 * Period;
        

        FILL <= x"FF";  -- 255 
        EN   <= '1';
        wait for 3 * CYCLES * Period;
        EN   <= '0';
        wait for 2 * Period;
        


        EN   <= '1';
        FILL <= x"20";
        wait for CYCLES * Period;
        FILL <= x"C0";
        wait for CYCLES * Period;
        FILL <= x"80";
        wait for CYCLES * Period;
        

        FILL <= x"80";
        EN   <= '0';
        wait for 2 * CYCLES * Period;
        

        EN   <= '1';
        wait for 2 * CYCLES * Period;
        

        FILL <= x"AA";
        EN   <= '1';
        wait for 50 * Period;
        CLR  <= '1';
        wait for 3 * Period;
        CLR  <= '0';
        wait for 2 * CYCLES * Period;
        
        report "end" severity failure;
        wait;
    end process;
    
end;

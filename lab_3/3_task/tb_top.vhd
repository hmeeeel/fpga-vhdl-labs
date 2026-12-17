library ieee;
use ieee.std_logic_1164.all;

entity tb_top is
end;

architecture Behavioral of tb_top is
component top
    Generic( N : natural := 34);
    Port(
        CLK, CLR, EN : in  std_logic;
        DI : in  std_logic_vector(N-1 downto 0);
        DO : out std_logic_vector(N-1 downto 0)
    );
end component; 

    constant N : natural := 8;    
    constant T : time := 10 ns;
    signal CLK, CLR, EN: std_logic :='0';
    signal DI, DO : std_logic_vector(N-1 downto 0);

begin
    DUT : top generic map(N => N) port map( CLK => CLK, CLR => CLR, EN  => EN, DI  => DI, DO  => DO );

    CLK <= not CLK after 5 ns;
    process
    begin

        wait for 2 * t;   

        EN <= '1';
        DI <= "11111111";
        wait for 2*t;

        
        EN <= '0'; 

        DI <= "00000000";
        wait for 2 * t;

        DI <= "01010101";
        wait for 2 * t; -- DO = 11111111


        EN  <= '1';
        DI  <= "10110101";
        wait for 2 * t;
        EN  <= '0';

        CLR <= '1';
        wait for 3 ns; 

        wait for 2 * t; 
        CLR <= '0';  
        wait for 2 * t; -- DO = 0
        
    report "end" severity failure;
    end process;

end Behavioral;

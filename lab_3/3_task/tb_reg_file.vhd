library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;

entity tb_reg_file is
end tb_reg_file;

architecture Behavioral of tb_reg_file is

    constant M : natural := 4;
    constant N : natural := 8;
    constant A : natural := 2;

    signal  CLR, WE : std_logic;
    signal CLK : std_logic:='0';
    signal WA, RA : std_logic_vector(A-1 downto 0);
    signal WD, RD : std_logic_vector(N-1 downto 0);
    
component reg_file
    Generic (
        M : natural := 4;
        N : natural := 8;
        A : natural := 2);
    Port (
        CLK, CLR, WE : in  std_logic;                     
        WA, RA : in  std_logic_vector(A-1 downto 0); 
        WD : in  std_logic_vector(N-1 downto 0); 
        RD : out std_logic_vector(N-1 downto 0)  
    );
end component;
    
begin

    uut : reg_file generic map (M => M, N => N, A => A)
                   port map (CLK => CLK, CLR => CLR, WE => WE, WA => WA, WD => WD, RA => RA, RD => RD);

    CLK <= not CLK after 5 ns;

    process
    begin

        wait for 20 ns;

        WA <= "00"; WD <= x"AA"; WE <= '1'; 
        wait for 10 ns;  
        WE <= '0'; 
        wait for 20 ns;
        
        RA <= "00"; WE <= '0';
        wait for 20 ns;
        
      
        WA <= "11"; WD <= x"12"; WE <= '1';
        wait for 10 ns;
        WE <= '0';
        wait for 20 ns;
        
        RA <= "00";
        wait for 20 ns;

        CLR <= '1';
        wait for 20 ns;


        report "END" severity failure;
        wait;
    end process;

end Behavioral;

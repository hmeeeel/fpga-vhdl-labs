library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_reg_file is
end tb_reg_file;

architecture Behavioral of tb_reg_file is

    constant N : natural := 16;
    constant A : natural := 5;  
    constant M : natural := 32; -- 2**a

    component reg_file is
    generic (
        N: natural := 16;
        A: natural := 5);
    Port (
        CLK, CLR: in  std_logic;
        WE : in  std_logic;  
        WA, RA1, RA2 : in  std_logic_vector(A - 1 downto 0);
        WDP: in  std_logic_vector(N - 1 downto 0);
        RDP1, RDP2 : out std_logic_vector(N - 1 downto 0));
    end component;

    signal CLK, CLR, WE  : std_logic := '0';
    signal WA   : std_logic_vector(A - 1 downto 0) := (others => '0');
    signal WDP  : std_logic_vector(N - 1 downto 0) := (others => '0');
    signal RA1, RA2 : std_logic_vector(A - 1 downto 0) := (others => '0');
    signal RDP1, RDP2 : std_logic_vector(N - 1 downto 0);

    constant HPeriod : time := 5 ns;
    constant Period  : time := 2 * HPeriod;

begin
    CLK <= not CLK after HPeriod;
    UUT : reg_file generic map (N => N, A => A)
        port map (CLK => CLK, CLR => CLR, WE => WE, WA => WA, WDP => WDP, RA1 => RA1, RDP1 => RDP1, RA2 => RA2,RDP2 => RDP2);

    Main : process
    begin
        CLR <= '0';
        WE  <= '0';
        wait for 3 * Period;


--ЗАПИСЬ 
        WE <= '1';
        
        WA  <= "00000";  WDP <= x"1111";
        wait for Period;
        
        WA  <= "00001"; WDP <= x"2222";
        wait for Period;

        WA  <= "00010";  WDP <= x"3333";
        wait for Period;
        
        WA  <= "00101"; WDP <= x"AAAA";
        wait for Period;
        
        WA  <= "01010"; WDP <= x"BBBB";
        wait for Period;
        
        WA  <= "11111"; WDP <= x"FFFF";
        wait for Period;
        
        WE <= '0';
        wait for Period;

--ЧТЕНИЕ
        RA1 <= "00000"; 
        wait for Period;

        RA1 <= "00001"; 
        wait for Period;
     
        RA1 <= "00101";  
        RA2 <= "01010";  
        wait for Period;
        
        
-- ЧТ И ЗАП
        RA1 <= "00101";
        RA2 <= "00101";
        wait for Period;
        
        
        -- Записываем  и одновременно читаем
        WE  <= '1';
        WA  <= "00101"; 
        WDP <= x"CAFE"; 
        RA1 <= "00101"; -- CAFE
        RA2 <= "00101"; -- CAFE
        wait for 1 ns;
        
        wait for Period;
        WE <= '0';
        wait for Period;
        
        WE  <= '1';
        WA  <= "01111";  
        WDP <= x"DEAD";
        RA1 <= "00000";  --1111
        RA2 <= "00001";  --2222
        wait for 1 ns;
        
        wait for Period;
        WE <= '0';
        
        RA1 <= "01111"; --DEAD
        wait for Period;
        
        
        WE  <= '0';
        WA  <= "00000";
        WDP <= x"9999";
        wait for Period;
        RA1 <= "00000";
        wait for Period;
        
        
        CLR <= '1';
        wait for Period;
        CLR <= '0';
        wait for Period;
        
        report "end" severity failure;
    end process;

end Behavioral;


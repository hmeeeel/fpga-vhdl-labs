library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity reg_file is 
    generic (
        N: natural := 8;
        A: natural := 3);
    Port (
        CLK, CLR: in  std_logic;
        WE : in  std_logic;  
        WA, RA1, RA2 : in  std_logic_vector(A - 1 downto 0);
        WDP: in  std_logic_vector(N - 1 downto 0);
        RDP1, RDP2 : out std_logic_vector(N - 1 downto 0));
end;

architecture beh of reg_file is 
    constant M : natural := 2 ** A; 
    constant ZEROS : std_logic_vector(N - 1 downto 0) := (others => '0');
    signal write_adr, read_adr1, read_adr2 : natural range 0 to M - 1; -- реализовать через std_logic_vector
    
    subtype t_reg_word is std_logic_vector(N - 1 downto 0);
    type    t_reg_file is array (1 to M - 1) of t_reg_word;
    signal REG_FILE : t_reg_file := (others => ZEROS);
begin
    write_adr <= to_integer(unsigned(WA));
    read_adr1 <= to_integer(unsigned(RA1));
    read_adr2 <= to_integer(unsigned(RA2));
    
    pwr: process (CLK)
    begin
    if rising_edge(CLK) then
         if CLR = '1' then
         
           -- for i in 0 to M-1 loop -- risc 5
           for i in 1 to m-1 loop
                reg_file(i)<= ZEROS;
            end loop;
            elsif WE = '1' then if write_adr > 0 then REG_FILE(write_adr) <= WDP;
            
           -- elseif WE = '1' then reg_file(write_adr) <= wdp;
            end if;
         end if;
    end if;
    end process;
    
    RDP2 <= ZEROS when read_adr2 = 0 else WDP when (WE = '1' and read_adr2 = write_adr) else  REG_FILE(read_adr2);
    RDP1 <= ZEROS when read_adr1 = 0 else WDP when (WE = '1' and read_adr1 = write_adr) else  REG_FILE(read_adr1);
   -- RDP1 <= WDP when (WE='1' and read_adr1 = write_adr) else reg_file(read_adr1);
   -- RDP2 <= WDP when (WE='1' and read_adr2 = write_adr) else reg_file(read_adr2); 
    
    --    if write_adr = '0' reg_file <= '0'; --risc 5
    -- если адреса подаются 0 то мы обрщ к конст 0 
end;

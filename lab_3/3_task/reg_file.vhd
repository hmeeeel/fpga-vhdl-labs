library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity reg_file is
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
end reg_file;

architecture Structural of reg_file is

    component top
        Generic( N : natural := 8);
        Port(
            CLK, CLR, EN   : in  std_logic;
            DI : in  std_logic_vector(N-1 downto 0);
            DO : out std_logic_vector(N-1 downto 0)
        );
    end component;
    
    type t_reg_array is array(0 to M-1) of std_logic_vector(N-1 downto 0);
    signal reg_out : t_reg_array;   
    
    signal we_dec : std_logic_vector(M-1 downto 0);
    
begin   

    process(WA, WE)
    begin
        we_dec <= (others => '0');
        if WE = '1' then
            we_dec(to_integer(unsigned(WA))) <= '1';
        end if;
    end process;
    
    
    gen : for i in 0 to M-1 generate
        reg_i : top  
            generic map ( N => N )
            port map (
                CLK => CLK,
                CLR => CLR,
                EN  => we_dec(i),
                DI  => WD,
                DO  => reg_out(i)
            );
    end generate;

    RD <= reg_out(to_integer(unsigned(RA)));
end;
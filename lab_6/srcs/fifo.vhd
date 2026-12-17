library ieee;
use ieee.std_logic_1164.all;

entity fifo is
generic (sd : natural := 2;
         k : natural := 2);
port (clk, rst, ce, pop, push : in std_logic;
      di : in std_logic_vector (k-1 downto 0);
      do : out std_logic_vector (k-1 downto 0);
      empty, full : out std_logic);
end;

architecture beh of fifo is 
subtype treg is std_logic_vector(k-1 downto 0);
type tstack is array (0 to sd-1) of treg;
signal stack : tstack;

-- signal tos : natural range 0 to sd; -- для lifo
signal wptr, rptr : natural range 0 to sd-1;
signal cnt : natural range 0 to sd;
signal do_push, do_pop : boolean;

constant allz : treg := (others => 'Z');
begin

do_push <= ce = '1' and push = '1' and cnt < sd;
do_pop <= ce = '1' and pop = '1' and cnt > 0;
    process (clk)
    variable vtos : natural range 0 to sd;
    begin
        if rising_edge(clk) then 
            if rst = '1' then wptr <= 0; rptr <= 0; cnt <=0;
            else 
                if do_push then
                    stack(wptr) <= di;
                    wptr <= (wptr +1) mod sd;
                end if; 
                if do_pop then
                    rptr <= (rptr +1) mod sd;
                end if; 
                
                if do_push and not do_pop then cnt <= cnt +1;
                elsif do_pop and not do_push then cnt <= cnt -1;
                end if;
            end if;
        end if;
    end process;
    

    do <= stack(rptr);
    empty <= '1' when cnt = 0 else '0';
    full <= '1' when cnt = sd else '0';
    
    
end;

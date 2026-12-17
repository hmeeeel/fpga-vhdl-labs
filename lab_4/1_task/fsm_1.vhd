library ieee;
use ieee.std_logic_1164.all;

entity fsm_1 is 
    port (
        CLK : in  std_logic;
        RST : in  std_logic;
        EN  : in  std_logic;
        Q   : out std_logic_vector(3 downto 0)
    );
end;

architecture beh of fsm_1 is
signal S : std_logic_vector(3 downto 0) := "1011";
signal S3n, S2n, S1n, S0n : std_logic;
begin 

    S0n <= not S(0);

    S1n <= (not S(3) and not S(1) and S(0)) or (not S(3) and S(1) and not S(0));

    S2n <= (not S(0) and S(2) and S(3)) or (not S(1) and S(2) and not S(3))
    or (S(0) and S(1) and not S(2) and not S(3));

    S3n <= (not S(3) and S(2) and S(1) and S(0)) or (S(3) and not S(2) and not S(1) and not S(0));


    process(clk)
    begin
        if rising_edge(clk) then 
            if rst = '1' then S(3) <= '0'; S(2) <= '0'; S(1) <= '0'; S(0) <= '0';
            elsif en = '1' then S(3) <= S3n; S(2) <= S2n; S(1) <= S1n; S(0) <= S0n;
            end if;
        end if;
    end process;
    
    Q(3) <= '1';
    Q(2) <= ((not S(3)) and (not S(2)) and (not S(1)) and S(0) ) or
            ((not S(3)) and (not S(2)) and S(1) and (not S(0))) or
            ((not S(3)) and S(2) and (not S(1)) and S(0) ) or
            ((not S(3)) and S(2) and S(1)  and (not S(0))) or
            (S(3)and (not S(2)) and (not S(1)) and (not S(0)));

    Q(1) <= ((not S(3)) and (not S(2)) and (not S(1)) and (not S(0))) or
            ((not S(3)) and (not S(2)) and (not S(1)) and  S(0) ) or
            ((not S(3)) and (not S(2)) and S(1)  and  S(0) ) or
            ((not S(3)) and S(2) and (not S(1)) and (not S(0))) or
            ((not S(3)) and S(2) and S(1) and (not S(0))) or
            ((not S(3)) and  S(2)  and S(1) and  S(0) ) or
            ( S(3)  and (not S(2)) and (not S(1)) and S(0) );

    Q(0) <= ((not S(3)) and (not S(2)) and (not S(1)) and (not S(0))) or
            ((not S(3)) and (not S(2)) and (not S(1)) and S(0) ) or
            ((not S(3)) and (not S(2)) and S(1)  and (not S(0))) or
            ((not S(3)) and S(2)  and (not S(1)) and (not S(0))) or
            ((not S(3)) and S(2)  and S(1)  and S(0) ) or
            (S(3)  and (not S(2)) and (not S(1)) and (not S(0)));
end;

library ieee;
use ieee.std_logic_1164.all;

entity w_delay is 
    generic (
        t : time := 1 ns
    );
    port (
        i : in std_logic;
        o : out std_logic
    );
    end;

architecture beh of w_delay is
begin
    o <=  transport i after t;
end;

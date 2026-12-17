library ieee;
use ieee.std_logic_1164.all;

entity not1 is
    generic (
        t : time := 1 ns
    );
    port(
        i0: in std_logic;
        y : out std_logic
    );
end;

architecture struct of not1 is
begin
    y <= not i0 after t;
end;

library ieee;
use ieee.std_logic_1164.all;

entity and2x1 is
    port (
        a, b : in std_logic;
        o : out std_logic
    );
end;
architecture struct of and2x1 is
begin
    o <= a and b;
end;
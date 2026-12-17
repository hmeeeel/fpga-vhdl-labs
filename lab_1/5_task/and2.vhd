library ieee;
use ieee.std_logic_1164.all;

entity and2 is
    port (
        i0, i1 : std_logic_vector (15 downto 10);
        y : out std_logic_vector (15 downto 10)
    );
end;

architecture struct of and2 is
begin
    y <= i0 and i1;
end;
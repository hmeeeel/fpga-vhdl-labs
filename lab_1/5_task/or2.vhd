library ieee;
use ieee.std_logic_1164.all;

entity or2 is
    port (
        i0, i1 : std_logic_vector (15 downto 10);
        y : out std_logic_vector (15 downto 10)
    );
end;

architecture struct of or2 is
begin
    y <= i0 or i1;
end;
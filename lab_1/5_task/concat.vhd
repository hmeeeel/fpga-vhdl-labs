library ieee;
use ieee.std_logic_1164.all;

entity concat is
    port (
        i0 : in std_logic_vector (15 downto 10);
        y : out std_logic_vector (15 downto 8)
    );
end;

architecture struct of concat is
begin
    y <=  "00" & i0;
end;
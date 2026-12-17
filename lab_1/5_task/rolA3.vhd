library ieee;
use ieee.std_logic_1164.all;

entity rol3L is
    port (
         i0 : in std_logic_vector (15 downto 10);
         y : out std_logic_vector (15 downto 10)
    );
end;

architecture struct of rol3L is
begin
    y <=  i0 (12 downto 10) & i0 (15 downto 13);
end;
library ieee;
use ieee.std_logic_1164.all;


entity xor2 is
    port (
        i0, i1 : in std_logic_vector (15 downto 10);
        y : out std_logic_vector (15 downto 10) 
    );
end;

architecture struct of xor2 is
begin
    y <= i0 xor i1;
end;
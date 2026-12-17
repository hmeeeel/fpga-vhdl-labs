library ieee;
use ieee.std_logic_1164.all;

entity or2 is
port (
    i0, i1 : in std_logic;
    y : out std_logic
);
end;

architecture struct of or2 is
begin 
    y <= i0 or i1;
end;
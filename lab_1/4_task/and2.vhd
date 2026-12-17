library ieee;
use ieee.std_logic_1164.all;

entity and2 is
    port (
        i0, i1 : in std_logic;
        y : out std_logic
    );
end;

architecture behavior of and2 is
begin
    y <= i0 and i1;
end;

library ieee;
use ieee.std_logic_1164.all;

entity mux2 is
    port (
        a, b, s: in std_logic;
        y : out std_logic
    );
end;

architecture struct of mux2 is
begin
    y <= a when s='0' else b;
end;
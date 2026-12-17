library ieee;
use ieee.std_logic_1164.all;

entity mux2 is
    generic (
        t : time := 2 ns;
        f : boolean := false
    );
    port (
        a, b, s: in std_logic;
        y : out std_logic
    );
end;

architecture struct of mux2 is
    signal q : std_logic;
begin
    --y <= (a when s='0' else b); -- f = nsa + sb
    q <= ((not s) and a) or (s and b);

    v1: if f generate
        y <= q after t;
    end generate;
    v2: if not f generate
        y <= transport q after t;
    end generate;


end;

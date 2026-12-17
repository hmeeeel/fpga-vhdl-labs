library ieee;
use ieee.std_logic_1164.all;

entity RCS is --ripple-carry subber
    port (
        a, b  : in  std_logic_vector (15 downto 10);
        s     : out std_logic_vector (7 downto 0)
    );
end;

architecture behavior of RCS is
    signal nb, c, p, g  : std_logic_vector (15 downto 10);
begin
-- A+NB+1

-- S = A XOR B XOR CIN   = P XOR CIN
-- COUT = AB +ACIN+BCIN = G + PCIN
    nb <= not b;

    p <= a xor nb;
    g <= a and nb;

    c(10) <= g(10) or (p(10));
    c(11) <= g(11) or (p(11) and c(10));
    c(12) <= g(12) or (p(12) and c(11));
    c(13) <= g(13) or (p(13) and c(12));
    c(14) <= g(14) or (p(14) and c(13));
    c(15) <= g(15) or (p(15) and c(14));

    s(0) <= not p(10);
    s(1) <= p(11) xor c(10);
    s(2) <= p(12) xor c(11);
    s(3) <= p(13) xor c(12);
    s(4) <= p(14) xor c(13);
    s(5) <= p(15) xor c(14);
    
    s(6) <= c(15);
    s(7) <= c(14) xor c(15);
end;
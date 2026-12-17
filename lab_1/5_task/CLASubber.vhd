library ieee;
use ieee.std_logic_1164.all;

entity CLASubber is --carry look ahead subber
port (
    a, b : in std_logic_vector (15 downto 10);
   -- cin : in std_logic;
    --s : out std_logic_vector (5 downto 0);

    --cout : out std_logic;
   -- overflow : out std_logic;
    s8bit : out std_logic_vector (7 downto 0)
);
end;

architecture behavior of CLASubber is 
    signal not_b : std_logic_vector (5 downto 0);
    signal p, g, c : std_logic_vector (5 downto 0);
    signal overflow_s : std_logic;
    signal s : std_logic_vector (5 downto 0);
    signal cout, overflow : std_logic;
    signal cin : std_logic;
begin
    cin <= '1';
    
    gen_b_mod: for i in 0 to 5 generate
       not_b(i) <= not b(i) ;
    end generate;

    gen_p_g_nb : for i in 0 to 5 generate
        p(i) <= a(i) xor not_b(i); 
        g(i) <= a(i) and not_b(i);
    end generate;

    c(0) <= g(0) or (p(0) and cin);
    c(1) <= g(1) or (p(1) and g(0)) or (p(1) and p(0) and cin);

    c(2) <= g(2) or 
    (p(2) and g(1)) or 
    (p(2) and p(1) and g(0)) or
    (p(0) and p(1) and p(2) and cin);

    c(3) <= g(3) or 
    (p(3) and g(2)) or
    (p(3) and p(2) and g(1)) or
    (p(3) and p(2) and p(1) and g(0)) or
    (p(3) and p(2) and p(1) and p(0) and cin);

    c(4) <= g(4) or 
    (p(4) and g(3)) or 
    (p(4) and p(3) and g(2)) or 
    (p(4) and p(3) and p(2) and g(1)) or
    (p(4) and p(3) and p(2) and p(1) and g(0)) or
    (p(4) and p(3) and p(2) and p(1) and p(0) and cin);

    c(5) <= g(5) or
    (p(5) and g(4)) or
    (p(5) and p(4) and g(3)) or
    (p(5) and p(4) and p(3) and g(2)) or
    (p(5) and p(4) and p(3) and p(2) and g(1)) or
    (p(5) and p(4) and p(3) and p(2) and p(1) and g(0)) or
    (p(5) and p(4) and p(3) and p(2) and p(1) and p(0) and cin);
 

    s(0) <= a(0) xor not_b(0) xor cin;

    gen_sum: for i in 1 to 5 generate
        s(i) <= a(i) xor not_b(i) xor c(i-1);
    end generate;

    s8bit(7) <= overflow;
    s8bit(6) <= c(5);
    s8bit(5 downto 0) <= s;

    overflow <= c(4) xor c(5); 

end;
library ieee;
use ieee.std_logic_1164.all;

entity comp5x3 is
port (
    gt_i, lt_i, eq_i, a_i, b_i : in std_logic;
    gt_o, lt_o, eq_o : out std_logic
);
end;


architecture struct of comp5x3 is
component and2x1 is
    port (
        a, b : in std_logic;
        o : out std_logic
    );
end component;
component or2x1 is
    port (
        a, b : in std_logic;
        o : out std_logic
    );
end component;
component not1 is
    port (
        i : in std_logic;
        o : out std_logic
    );
end component;
signal nB, nA, AnB, t_eq_AnB, BnA, t_eq_BnA, res_eqAB, LtAB, GtAB, nEqAB, EqAB : std_logic;
begin
    notB     : not1   port map (i => b_i,                 o => nB);
    andAnB   : and2x1 port map (a => a_i,      b => nB,   o => AnB);
    eq_AnB   : and2x1 port map (a => eq_i,     b => AnB,  o => t_eq_AnB);
    res_GtAB : or2x1  port map (a => t_eq_AnB, b => gt_i, o => GtAB);    
    gt_o <= GtAB;
--gt_o <= gt_i or (eq_i and (a_i and (not b_i)));

    notA     : not1   port map (i => a_i,                 o => nA);
    andBnA   : and2x1 port map (a => nA,       b => b_i,  o => BnA);
    eq_BnA   : and2x1 port map (a => eq_i,     b => BnA,  o => t_eq_BnA);
    res_LtAB : or2x1  port map (a => t_eq_BnA, b => lt_i, o => LtAB);
    lt_o <= LtAB;
--lt_o <= lt_i or (eq_i and ((not a_i) and (b_i)));

    orEqAB  : or2x1  port map (a => GtAB,  b => LtAB, o => EqAB);
    nOrEqAB : not1   port map (i => EqAB,             o => nEqAB);
    Eq_AB   : and2x1 port map (a => nEqAB, b => eq_i, o => res_eqAB);
    eq_o <= res_eqAB;
--eq_o <= eq_i and (a_i xnor b_i);
end;

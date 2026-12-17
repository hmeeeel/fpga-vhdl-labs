library ieee;
use ieee.std_logic_1164.all;

entity top is
    port(
        sw_i : in std_logic_vector(3 downto 0);
        led_o : out std_logic_vector(15 downto 12)
    );
end;

architecture struct of top is
component mux2
    port (
        a, b, s: in std_logic;
        y : out std_logic
    );
end component;

component not1
    port(
        i0: in std_logic;
        y : out std_logic
    );
end component;
    signal a, b, c, d, ya_BD, ya_BC, yo_BDBC : std_logic;
    signal nC, nD, ya_nCnD, ya_CD, ya_AnC : std_logic;
    signal yo_nCnDCD : std_logic;
    signal nA, nB, ya_nAnB, ya_nAnBD, ya_nAnBC : std_logic;
    signal ya_nCnDB, ya_nBnD, ya_nBnDC : std_logic;
    signal yo_nAnBD_nAnBC, yo_nCnDB_nBnDC : std_logic;
    signal ya_nAnD, ya_AnB, ya_AnBD, y_d_c, y_b_dc, y_a_bdc, y_na_nb, y_nanb_dc, y_c_b : std_logic;
    signal y_nd_cb, y_a_nc, y_c_d, y_cd_nc: std_logic;
    constant zero : std_logic := '0';
    constant one : std_logic := '1';
begin
    
    --3
    and_BD :    mux2 port map (a => '0',     b => sw_i(2), s => sw_i(0), y => ya_BD);
    and_BC :    mux2 port map (a => '0',     b => sw_i(2), s => sw_i(1), y => ya_BC);
    or_BD_BC :  mux2 port map (a => ya_BD,   b => '1',     s => ya_BC,   y => yo_BDBC);
    or_BDBC_A : mux2 port map (a => yo_BDBC, b => '1',     s => sw_i(3), y => led_o(15));
    
    --or_d_c : mux2 port map (d, one, c, y_d_c);
    --and_b_dc : mux2 port map (zero, b, y_d_c, y_b_dc);
    --or_a_bdc : mux2 port map (sw_i(3), one,y_b_dc, led_o(15)); --y_a_bdc
     
    --2
    --notA : mux2 port map (sw_i(3), nA);
    --notB : mux2 port map (sw_i(2), nB);
    --and_na_nb : mux2 port map (zero, na, nb, y_na_nb);
    --and_nanb_dc : mux2 port map (zero,y_na_nb, y_d_c, y_nanb_dc);
    --xor_c_b : mux2 port map (sw_i(1), zero, nc, y_c_b);
    --and_nd_cb : mux2 port map (zero, nd, y_c_b, y_nd_cb);
    --or_nd_cb_nanb_dc : mux2  port map (y_nd_cb, one, y_nanb_dc, led_o(14)); --y_nanb_dc
    
    --1
    --and_a_nc : mux2 port map (sw_i(3), zero, nc, y_a_nc);
    --xnor_c_d : mux2 port map (nc, zero, sw_i(1), y_c_d);
    --or_cd_nc : mux2 port map (y_c_d, one, y_a_nc, led_o(13)); --y_cd_nc
    
    
    --2
    notC : not1 port map (i0 => sw_i(1), y => nC);
    notD : not1 port map (i0 => sw_i(0), y => nD);
    and_nCnD :       mux2 port map (a => '0',       b => nC,      s => nD,      y => ya_nCnD);
    and_CD :         mux2 port map (a => '0',       b => sw_i(1), s => sw_i(0), y => ya_CD);
    and_AnC :        mux2 port map (a => '0',       b => sw_i(3), s => nC,      y => ya_AnC);
    or_nCnD_CD :     mux2 port map (a => ya_nCnD,   b => '1',     s => ya_CD,   y => yo_nCnDCD);
    or_nCnD_CD_AnC : mux2 port map (a => yo_nCnDCD, b => '1',     s => ya_AnC,  y => led_o(13)); -- led_o(14)
    
    and_nAnB :  mux2 port map (a => '0', b => nA,      s => nB,      y => ya_nAnB);
    and_nAnBD : mux2 port map (a => '0', b => ya_nAnB, s => sw_i(0), y => ya_nAnBD);
    and_nAnBC : mux2 port map (a => '0', b => ya_nAnB, s => sw_i(1), y => ya_nAnBC);
    and_nCnDB : mux2 port map (a => '0', b => ya_nCnD, s => sw_i(2), y => ya_nCnDB);
    and_nBnD :  mux2 port map (a => '0', b => nB,      s => nD,      y => ya_nBnD);
    and_nBnDC : mux2 port map (a => '0', b => ya_nBnD, s => sw_i(1), y => yA_nBnDC);
    
    or_nAnBD_nAnBC : mux2 port map (a => ya_nAnBD,  b => '1', s => ya_nAnBC, y => yo_nAnBD_nAnBC);
    or_nCnDB_nBnDC : mux2 port map (a => ya_nCnDB , b => '1', s => ya_nBnDC, y => yo_nCnDB_nBnDC);
    or_nAnBD_nAnBC_nCnDB_nBnDC : mux2 port map (a => yo_nAnBD_nAnBC, b => '1', s => yo_nCnDB_nBnDC, y => led_o(14)); --led_o(13)
    
    
    --0
    notA : not1 port map (i0 => sw_i(3), y => nA);
    notB : not1 port map (i0 => sw_i(2), y => nB);
    and_nAnD : mux2 port map (a => zero, b => nA,      s => nD,      y => ya_nAnD);
    and_AnB :  mux2 port map (a => zero, b => sw_i(3), s => sw_i(0), y => ya_AnB); --s => sw_i(0)   s => nB
    and_AnBD : mux2 port map (a => zero, b => ya_AnB,  s => sw_i(0), y => ya_AnBD); --b => ya_AD         
    or_AnBD :  mux2 port map (a => ya_nAnD, b => one,  s => ya_AnBD, y => led_o(12));
end;

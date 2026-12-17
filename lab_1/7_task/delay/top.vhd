library ieee;
use ieee.std_logic_1164.all;

entity top is
    generic (
        f_opt : boolean := false
    );
    port(
    sw_i : in std_logic_vector(3 downto 0);
    led_o : out std_logic_vector(15 downto 12)
    );
end;

architecture struct of top is
    component mux2
    generic (
        t : time;
        f : boolean
    );
    port (
        a, b, s: in std_logic;
        y : out std_logic
    );
    end component;

    component not1
    generic (
        t : time
    );
    port(
        i0: in std_logic;
        y : out std_logic
    );
    end component;

    component w_delay
    generic (
        t : time
    );

    port (
        i : in std_logic;
        o : out std_logic
    );
    end component;

    signal a, b, c, d, ya_BD, ya_BC, yo_BDBC : std_logic;
    signal nC, nD, ya_nCnD, ya_CD, ya_AnC : std_logic;
    signal yo_nCnDCD : std_logic;
    signal nA, nB, ya_nAnB, ya_nAnBD, ya_nAnBC : std_logic;
    signal ya_nCnDB, ya_nBnD, ya_nBnDC : std_logic;
    signal yo_nAnBD_nAnBC, yo_nCnDB_nBnDC : std_logic;
    signal ya_nAnD, ya_AnB, ya_AnBD, y_d_c, y_b_dc, y_a_bdc, y_na_nb, y_nanb_dc, y_c_b, ya_AD : std_logic;
    signal y_nd_cb, y_a_nc, y_c_d, y_cd_nc: std_logic;
    
    signal yo_CD, ya_BCD, ya_nAnBCpD, yx_BC, ya_nD_CB, ynx_CD : std_logic;
    signal ya_nAnBCpD_d, ya_AnC_d, led12_d, led13_d, led_o_12, led_o_13, led_o_15, d_B, d_A13,d_A15, d_nD, d_B14, d_C14, d_C13, d_D13, d_A12, d_D12: std_logic;
    constant zero : std_logic := '0';
    constant one : std_logic := '1';
    constant t1 : time := 1 ns;
    constant t2 : time := 2 ns;
    constant t3 : time := 3 ns;
    constant t4 : time := 4 ns;
    constant t5 : time := 5 ns;
    signal d_sw : std_logic_vector(3 downto 0);
begin
    -- sw_i(0) = d, sw_i(1) = c, sw_i(2) = b, sw_i(3) = a

    --w0 : w_delay generic map (t => t1) port map (i => sw_i(0), o => d_sw(0));
    --w2 : w_delay generic map (t => t1) port map (i => sw_i(2), o => d_sw(2));
    --w3 : w_delay generic map (t => t1) port map (i => sw_i(3), o => d_sw(3));
    --w1 : w_delay generic map (t => t1) port map (i => sw_i(1), o => d_sw(1));

    notA : not1 generic map (t => t1) port map (i0 => sw_i(3), y => nA);
    notB : not1 generic map (t => t1) port map (i0 => sw_i(2), y => nB);
    notC : not1 generic map (t => t1) port map (i0 => sw_i(1), y => nC);
    notD : not1 generic map (t => t1) port map (i0 => sw_i(0), y => nD);

    orig_func : if not f_opt generate

    -- LED_15 = 3 : A + BD + BC
    and_BD :    mux2 generic map (t => t2, f => false) port map (a => '0',     b => sw_i(2), s => sw_i(0), y => ya_BD);
    and_BC :    mux2 generic map (t => t2, f => false) port map (a => '0',     b => sw_i(2), s => sw_i(1), y => ya_BC);
    or_BD_BC :  mux2 generic map (t => t3, f => false) port map (a => ya_BD,   b => '1',     s => ya_BC,   y => yo_BDBC);
    or_BDBC_A : mux2 generic map (t => t3, f => false) port map (a => yo_BDBC, b => '1',     s => sw_i(3), y => led_o(15));

    -- LED_14 = 2 : nAnB + nAnBC + nCnDB + nBCnD
    and_nAnB :  mux2 generic map (t => t2, f => false) port map (a => '0', b => nA,      s => nB,      y => ya_nAnB);
    and_nAnBD : mux2 generic map (t => t2, f => false) port map (a => '0', b => ya_nAnB, s => sw_i(0), y => ya_nAnBD);
    and_nAnBC : mux2 generic map (t => t2, f => false) port map (a => '0', b => ya_nAnB, s => sw_i(1), y => ya_nAnBC);
    and_nCnDB : mux2 generic map (t => t2, f => false) port map (a => '0', b => ya_nCnD, s => sw_i(2), y => ya_nCnDB);
    and_nBnD :  mux2 generic map (t => t2, f => false) port map (a => '0', b => nB,      s => nD,      y => ya_nBnD);
    and_nBnDC : mux2 generic map (t => t2, f => false) port map (a => '0', b => ya_nBnD, s => sw_i(1), y => yA_nBnDC);

    or_nAnBD_nAnBC :             mux2  generic map (t => t3, f => false) port map (a => ya_nAnBD,       b => '1', s => ya_nAnBC,       y => yo_nAnBD_nAnBC);
    or_nCnDB_nBnDC :             mux2  generic map (t => t3, f => false) port map (a => ya_nCnDB ,      b => '1', s => ya_nBnDC,       y => yo_nCnDB_nBnDC);
    or_nAnBD_nAnBC_nCnDB_nBnDC : mux2  generic map (t => t3, f => false) port map (a => yo_nAnBD_nAnBC, b => '1', s => yo_nCnDB_nBnDC, y => led_o(14));

    -- LED_13 = 1 : nACnD + AnBnC + nAnBCD
    and_nCnD :       mux2 generic map (t => t2, f => false) port map (a => '0',       b => nC,      s => nD,      y => ya_nCnD);
    and_CD :         mux2 generic map (t => t2, f => false) port map (a => '0',       b => sw_i(1), s => sw_i(0), y => ya_CD);
    and_AnC :        mux2 generic map (t => t2, f => false) port map (a => '0',       b => sw_i(3), s => nC,      y => ya_AnC);
    or_nCnD_CD :     mux2 generic map (t => t3, f => false) port map (a => ya_nCnD,   b => '1',     s => ya_CD,   y => yo_nCnDCD);
    or_nCnD_CD_AnC : mux2 generic map (t => t3, f => false) port map (a => yo_nCnDCD, b => '1',     s => ya_AnC,  y => led_o(13));

    -- LED_12 = 0 : nAnD + AD
    and_nAnD :   mux2 generic map (t => t2, f => false) port map (a => zero,    b => nA,      s => nD,      y => ya_nAnD);
    and_AD :     mux2 generic map (t => t2, f => false) port map (a => zero,    b => sw_i(3), s => sw_i(0), y => ya_AD);
    or_nAnD_AD : mux2 generic map (t => t3, f => false) port map (a => ya_nAnD, b => one,     s => ya_AD,   y => led_o(12));
    end generate;

    opt_func : if f_opt generate

    -- LED_15 : A + B(D+C) = 8 +2
    or_CD :    mux2 generic map (t=>t3, f=>true) port map (a => sw_i(1), b => '1', s => sw_i(0), y => yo_CD);

    w_B : w_delay generic map (t => 3 ns) port map (i => sw_i(2), o => d_B);
    and_BCD :  mux2 generic map (t=>t2, f=>true) port map (a=>'0',       b=>yo_CD, s=>d_B,   y=>ya_BCD);
        w_A15 : w_delay generic map (t => 5 ns) port map (i => sw_i(3), o => d_A15);
    or_A_BCD : mux2 generic map (t=>t3, f=>true) port map (a=>ya_BCD,    b=>'1',   s=>d_A15,   y=>led_o_15);
    w_15_out : w_delay generic map (t => 2 ns) port map (i => led_o_15, o => led_o(15));

    -- LED_14 : nAnB(D+C) + nD(C xor B) = 10

    and_nAnB:    mux2 generic map (t=>t2, f=>true) port map (a=>'0', b=>nA,      s=>nB,    y=>ya_nAnB);
    and_nAnB_CD: mux2 generic map (t=>t2, f=>true) port map (a=>'0', b=>ya_nAnB, s=>yo_CD, y=>ya_nAnBCpD);

    w_14 : w_delay generic map (t => 2 ns) port map (i => ya_nAnBCpD, o => ya_nAnBCpD_d);
    w_B_xor: w_delay generic map(t=>1 ns) port map(i=>sw_i(2), o=>d_B14);
    w_C_xor: w_delay generic map(t=>1 ns) port map(i=>sw_i(1), o=>d_C14);
        xor_CB: mux2 generic map(t=>t4, f=>true)
        port map(a=>d_B14, b=>nB, s=>d_C14, y=>yx_BC);
    w_nD : w_delay generic map (t => 4 ns) port map (i => nD, o => d_nD);
    and_nD_CB :    mux2 generic map (t=>t2, f=>true)  port map (a => '0',      b=> yx_BC, s=>d_nD,       y=>ya_nD_CB);
    --or_nAnB_CD_CB: mux2 generic map (t=>t3, f=>false)  port map (a=>ya_nAnBCpD, b=>'1',    s=>ya_nD_CB, y=>led_o(14));
    or_nAnB_CD_CB: mux2 generic map (t=>t3, f=>true)  port map (a=>ya_nAnBCpD_d, b=>'1',    s=>ya_nD_CB, y=>led_o(14));

    -- LED_13 = 1 : C xnor D + AnC = 9+1
    w_C_xn: w_delay generic map(t=>1 ns) port map(i=>sw_i(1), o=>d_C13);
    w_D_xn: w_delay generic map(t=>1 ns) port map(i=>sw_i(0), o=>d_D13);

    xnor_CD:   mux2 generic map (t=>t5, f=>true) port map (a=>nC,     b=>d_C13, s=>d_D13, y=>ynx_CD);
    w_A13 : w_delay generic map (t => 1 ns) port map (i => sw_i(3), o => d_A13);
    and_AnC:   mux2 generic map (t=>t2, f=>true) port map (a=>'0',    b=>d_A13, s=>nC,      y=>ya_AnC);

    w_13 : w_delay generic map (t => 3 ns) port map (i => ya_AnC, o => ya_AnC_d);

    --or_CD_AnC: mux2 generic map (t=>t3, f=>false) port map (a=>ynx_CD, b=>'1',     s=>ya_AnC,  y=>led_o(13));
    or_CD_AnC: mux2 generic map (t=>t3, f=>true) port map (a=>ynx_CD, b=>'1',     s=>ya_AnC_d,  y=>led_o_13);
    w_13_out : w_delay generic map (t => 1 ns) port map (i => led_o_13, o => led_o(13));

    -- LED_12 = 0 : A xnor D = 6 +4
    w_A_xn: w_delay generic map(t=>1 ns) port map(i=>sw_i(3), o=>d_A12);
    w_D_xn2: w_delay generic map(t=>1 ns) port map(i=>sw_i(0), o=>d_D12);
    xnor_DA: mux2 generic map(t=>t5, f=>true) port map(a=>nA, b=>d_A12, s=>d_D12, y=>led_o_12);
    w_12 : w_delay generic map (t => 4 ns) port map (i => led_o_12, o => led_o(12));
    end generate;
end;

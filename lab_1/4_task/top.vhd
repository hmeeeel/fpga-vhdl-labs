library ieee;
use ieee.std_logic_1164.all;

entity top is
    port (
        sw_i : in std_logic_vector (15 downto 12);
        led_o : out std_logic_vector (4 downto 0)
    );
end;


architecture struct of top is
component not1
    port(
         i: in std_logic;
         y : out std_logic
    );
end component;

component and2 
    port (
         i0, i1 : in std_logic;
         y : out std_logic
    );
end component;

component or2 is 
    port (
        i0, i1 : in std_logic;
        y : out std_logic
    );
end component;

    signal n_sw_i : std_logic_vector ( 15 downto 12);
    signal y_na_c, y_nd_b, y_na_b_c, y_b_nd, y_d_a,  y_b_nd_d_a : std_logic;
    signal y_1, y_2, y_o : std_logic;
begin

    -- sw_i(15)-a, sw_i(14) - b, sw_i(13) - c, sw_i(12) - d
    not_a : not1 port map (i => sw_i(15), y => n_sw_i(15));
    not_b : not1 port map (i => sw_i(14), y => n_sw_i(14));
    not_c : not1 port map (i => sw_i(13), y => n_sw_i(13));
    not_d : not1 port map (i =>sw_i(12),  y => n_sw_i(12));
    
    
    or_nd_b :       or2 port map  (i0 => n_sw_i(12), i1 => sw_i(14), y => y_nd_b);
    and_na_c :      and2 port map (i0 => n_sw_i(15), i1 => sw_i(13), y => y_na_c);
    and_na_c_nd_b : and2 port map (i0 => y_nd_b,     i1 => y_na_c,   y => y_1); --y_1 = na_c_nd_b
    
    and_b_nd :        and2 port map (i0 => sw_i(14),   i1 => n_sw_i(12), y => y_b_nd);
    and_d_a :         and2 port map (i0 => sw_i(12),   i1 => sw_i(15),   y => y_d_a);
    or_b_nd_d_a :     or2 port map  (i0 => y_b_nd,     i1 => y_d_a,      y => y_b_nd_d_a);
    and_nc_b_nd_d_a : and2 port map (i0 => n_sw_i(13), i1 =>y_b_nd_d_a,  y => y_2); --y_2 = nc_b_nd_d_a
    
    or_y1_y2 : or2 port map (i0 => y_1, i1 => y_2, y => y_o);

    led_o(4 downto 1) <= sw_i;   
    led_o(0) <= y_o; 
end;







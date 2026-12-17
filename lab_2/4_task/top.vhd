library ieee;
use ieee.std_logic_1164.all;

entity top is
    port (
        sw_i : in std_logic_vector (15 downto 10); -- A - 15 downto 13  B - 12 downto 10
        led_o : out std_logic_vector(2 downto 0)
    );
end;

architecture struct of top is
    component comp5x3 is
    port (
        gt_i, lt_i, eq_i, a_i, b_i : in std_logic;
        gt_o, lt_o, eq_o : out std_logic
    );
    end component;
    signal gt_0, lt_0, eq_0, gt_1, lt_1, eq_1 , gt_2, lt_2, eq_2  : std_logic;
    constant zero : std_logic := '0';
    constant one : std_logic := '1';
    
begin
    comp2bit : comp5x3 port map (gt_i => zero, lt_i => zero, eq_i => one, a_i => sw_i(15), b_i => sw_i(12), gt_o => gt_2, lt_o => lt_2, eq_o => eq_2);

    comp1bit : comp5x3 port map (gt_i => gt_2, lt_i => lt_2, eq_i => eq_2, a_i => sw_i(14), b_i => sw_i(11), gt_o => gt_1, lt_o => lt_1, eq_o => eq_1);

    comp0bit : comp5x3 port map (gt_i => gt_1, lt_i => lt_1, eq_i => eq_1, a_i => sw_i(13), b_i => sw_i(10), gt_o => gt_0, lt_o => lt_0, eq_o => eq_0);

    led_o (2) <= gt_0;
    led_o (1) <= lt_0;
    led_o (0) <= eq_0;
end;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_top_test is
end entity;

architecture sim of tb_top_test is
constant CLK_PERIOD   : time     := 10 ns;
constant CLKS_PER_BIT : natural := 8;
constant BIT_TIME     : time     := CLKS_PER_BIT * CLK_PERIOD;
constant N_BYTES      : natural := 1024;   -- 256 * DE AD BE EF

signal clk : std_logic := '0';
signal sw : std_logic_vector(1 downto 0) := "00";
signal led : std_logic_vector(1 downto 0);
signal tx : std_logic;
signal finished : boolean := false;

    type vector_t is array (0 to 3) of std_logic_vector(7 downto 0);
    constant DEADBEEF : vector_t := (x"DE", x"AD", x"BE", x"EF");
begin

    clk <= not clk after CLK_PERIOD / 2 when not finished else '0';

    dut : entity work.top
        generic map (N_BYTES => N_BYTES, K => x"0008", SIM => true)
        port map (clk => clk, sw => sw, led => led, tx => tx);

    p_check : process
    variable expected, got : std_logic_vector(7 downto 0);
    variable errors : natural := 0;
    begin
        wait for 100 ns;

        -- sw(1)=1 -> DEADBEEF, sw(0)=1 -> пуск
        sw <= "11";

        for n in 0 to N_BYTES - 1 loop
            expected := DEADBEEF(n mod 4); -- 1023=3=ef

            -- старт-бит: спад tx
            wait until falling_edge(tx) for 1 ms;
            assert tx = '0' report "No start bit" severity failure;

            wait for BIT_TIME / 2;
            for i in 0 to 7 loop
                wait for BIT_TIME;
                got(i) := tx;
            end loop;

            wait for BIT_TIME;
            assert tx = '1' report "No stop bit" severity failure;

            if got /= expected then
                errors := errors + 1;
                report "ERROR" severity error;
            end if;
        end loop;

        assert errors = 0 report "TEST FAILED" severity failure;
        report "TEST PASSED";
        finished <= true;
        wait;
    end process;
end;


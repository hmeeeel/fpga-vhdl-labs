library ieee;
use ieee.std_logic_1164.all;

entity tb_mp is
end;

architecture beh of tb_mp is
    constant AW,DW  : natural := 4;
    constant T  : time    := 10 ns;

    signal clk,clr,ce  : std_logic := '0';
    signal dir : std_logic := '1';
    signal do  : std_logic_vector(DW-1 downto 0);
begin
    uut : entity work.mp_rev
        generic map (aw => AW, dw => DW)
        port map (clk => clk, clr => clr, ce => ce, dir => dir, do => do);

    clk <= not clk after T/2;

    sim : process
    begin
        -- 1. сброс
        clr <= '1'; ce <= '0'; dir <= '1';
        wait for 2*T;
        clr <= '0';
        wait for 2*T;

        -- 2. счёт вверх
        ce <= '1'; dir <= '1';
        wait for 18*T;

        -- 3. счёт вниз
        dir <= '0';
        wait for 18*T;

        -- 4. переключение направления в середине цикла
        dir <= '1';
        wait for 6*T;
        dir <= '0';
        wait for 6*T;
        dir <= '1';
        wait for 6*T;

        -- 5. остановка и сброс
        ce <= '0';
        wait for 4*T;
        clr <= '1';
        wait for 2*T;
        clr <= '0';
        wait for 4*T;

        report "end of tb_top" severity failure;
    end process;
end;
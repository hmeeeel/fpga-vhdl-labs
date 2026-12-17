library ieee;
use ieee.std_logic_1164.all;

entity tb_mp is
end;

architecture beh of tb_mp is
    constant AW : natural := 3;
    constant DW : natural := 9;
    constant T  : time    := 10 ns;

    signal clk, clr, ce, x  : std_logic := '0';
    signal do  : std_logic_vector(DW-2*AW-1 downto 0); 
begin
    uut : entity work.mp_moore
        generic map (aw => AW, dw => DW)
        port map (x => x, clr => clr, clk => clk, ce => ce, do => do);

    clk <= not clk after T/2;

    sim : process
    begin
        -- 1. сброс в адрес 000
        clr <= '1'; ce <= '0'; x <= '0';
        wait for 2*T;
        clr <= '0';
        wait for 2*T;

        -- 001,010,100,001,010,100,001,010, 
        ce <= '1'; x <= '1';
        wait for 18*T; 

        -- 3. X = '0': пауза (адрес не меняется, DO "замирает")
        x <= '0';
        wait for 6*T;

        -- 4. ветвление: несколько шагов X='1', потом снова пауза
        x <= '1';
        wait for 3*T;
        x <= '0';
        wait for 3*T;
        x <= '1';
        wait for 3*T;

        -- 5. CE = '0' - остановка независимо от X
        ce <= '0';
        wait for 4*T;

        -- 6. сброс в начальный адрес во время работы
        ce <= '1'; x <= '1';
        wait for 4*T;
        clr <= '1';
        wait for 2*T;
        clr <= '0';
        wait for 6*T;

        report "end of tb_mp_moore" severity failure;
    end process;
end;
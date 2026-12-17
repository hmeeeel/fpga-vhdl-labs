library ieee;
use ieee.std_logic_1164.all;

entity tb_mp is
end;

architecture beh of tb_mp is
    constant AW, DW : natural := 4;
    constant T  : time    := 10 ns;
    signal clk, clr, ce  : std_logic := '0';
    signal do  : std_logic_vector(DW-1 downto 0);
begin
    uut : entity work.mp_auto
        generic map (aw => AW, dw => DW)
        port map (clk => clk, clr => clr, ce => ce, do => do);

    clk <= not clk after T/2;

    sim : process
    begin
    
        -- 1. сброс CLR
        clr <= '1'; ce <= '0';
        wait for 2*T;
        clr <= '0';
        wait for 2*T;

        -- 2. полный цикл обхода всех адресов ROM
        ce <= '1';
        wait for 34*T;

        -- 3. остановка при CE = '0'
        ce <= '0';
        wait for 6*T;

        -- 4. сброс "на ходу"
        ce <= '1';
        wait for 5*T;
        clr <= '1';
        wait for 2*T;
        clr <= '0';
        wait for 8*T;

        report "end of tb_mp_auto" severity failure;
    end process;
end;
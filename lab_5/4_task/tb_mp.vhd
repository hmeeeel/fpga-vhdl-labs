library ieee;
use ieee.std_logic_1164.all;

entity tb_mp_upc is
end;

architecture beh of tb_mp_upc is
    constant AW        : natural := 3;
    constant DW        : natural := 10; 
    constant PAUSE_CYC : natural := 1;
    constant T         : time    := 10 ns;

    signal clk : std_logic := '0';
    signal clr : std_logic := '0';
    signal x   : std_logic := '1';
    signal do  : std_logic_vector(DW-2*AW-2 downto 0);   -- 2 downto 0 (без бита pCE)
begin
    uut : entity work.mp_upc
        generic map (aw => AW, vw => 3, PAUSE_CYC => PAUSE_CYC)
        port map (clr => clr, clk => clk, x => x, do => do);

    clk <= not clk after T/2;

    sim : process
    begin
        -- 1. сброс
        clr <= '1'; x <= '1';
        wait for 2*T;
        clr <= '0';

        -- 2. X = '1': чередование "рабочая микрокоманда / пауза"
        wait for 30*T; 

        -- 3. X = '0' (переход на aaa = addr): автомат стоит на месте
        x <= '0';
        wait for 8*T;

        -- 4. снова X = '1'
        x <= '1';
        wait for 12*T;

        -- 5. сброс на ходу
        clr <= '1';
        wait for 2*T;
        clr <= '0';
        wait for 8*T;

        report "end of tb_mp_upc" severity failure;
    end process;
end;
library ieee;
use ieee.std_logic_1164.all;

entity start_ctrl is
    generic (DEBOUNCE_CLKS : natural := 1_000_000;    -- 10 мс при 100 МГц
             SETTLE_CLKS   : natural := 50_000_000);  -- 0.5 с при 100 МГц
    port (clk, sw0, idle      : in  std_logic;
          start  : out std_logic := '0'; 
          settling : out std_logic);
end;

architecture beh of start_ctrl is
    signal db_cnt  : natural range 0 to DEBOUNCE_CLKS := 0;
    signal en_db, en_prev : std_logic := '0';
    signal st_cnt  : natural range 0 to SETTLE_CLKS := 0;
    signal settled, req : std_logic := '0';
begin
    process(clk)
    begin
        if rising_edge(clk) then
            -- дребезг
            if sw0 = en_db then db_cnt <= 0;
            elsif db_cnt = DEBOUNCE_CLKS then
                en_db  <= sw0;
                db_cnt <= 0;
            else db_cnt <= db_cnt + 1;
            end if;

            -- SETTLE - одинаковое время задержки 
            if settled = '0' then
                if st_cnt = SETTLE_CLKS then settled <= '1';
                else st_cnt <= st_cnt + 1;
                end if;
            end if;

            en_prev <= en_db;

            -- запрос: фронт вверх ставит, SW0 = 0 снимает
            if en_db = '0' then req <= '0';
            elsif en_prev = '0' then req <= '1';
            end if;

            -- запуск
            -- FSM + FIFO + UART - idle = 1
            start <= '0';
            if req = '1' and en_db = '1' and settled = '1' and idle = '1' then 
                start <= '1';
                req   <= '0';
            end if;
        end if;
    end process;

    settling <= not settled;
end;


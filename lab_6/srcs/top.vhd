library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top is
    generic (N_BYTES       : natural := 1024;
             K             : std_logic_vector(15 downto 0) := x"0364";
             DEBOUNCE_CLKS : natural := 1_000_000;
             SETTLE_CLKS   : natural := 50_000_000;
             SIM           : boolean := false);
    port (clk : in  std_logic;
          sw  : in  std_logic_vector(1 downto 0);
          led : out std_logic_vector(2 downto 0);   -- settle, done, busy
          tx  : out std_logic);
end;

architecture beh of top is
    signal sw_meta, sw_sync   : std_logic_vector(1 downto 0) := "00";
    signal puf_meta, puf_sync : std_logic_vector(7 downto 0) := x"00";
    signal addr : unsigned(9 downto 0);
    signal puf_data, test_data, tx_data, fifo_out : std_logic_vector(7 downto 0);
    signal wr, rd, full, empty, tx_busy : std_logic;
    signal start, settling, fsm_busy, idle : std_logic;
    signal test_mode : std_logic := '0';
begin
    puf_i : entity work.puf_inv
        generic map (N_BYTES => N_BYTES, SIM => SIM)
        port map (addr => addr, data => puf_data);

    process(clk)
    begin
        if rising_edge(clk) then
            sw_meta  <= sw;        sw_sync  <= sw_meta;
            puf_meta <= puf_data;  puf_sync <= puf_meta;
        end if;
    end process;

    process(clk)
    begin
        if rising_edge(clk) then
            if start = '1' then test_mode <= sw_sync(1); end if;
        end if;
    end process;

    with addr(1 downto 0) select test_data <=
        x"DE" when "00",
        x"AD" when "01",
        x"BE" when "10",
        x"EF" when others;

    tx_data <= test_data when test_mode = '1' else puf_sync;

    ctrl_i : entity work.start_ctrl
        generic map (DEBOUNCE_CLKS => DEBOUNCE_CLKS, SETTLE_CLKS => SETTLE_CLKS)
        port map (clk => clk, sw0 => sw_sync(0), idle => idle,
                  start => start, settling => settling);

    reader_i : entity work.mp_fsm_reader
        generic map (N_BYTES => N_BYTES)
        port map (clk => clk, start => start, fifo_full => full,
                  addr => addr, fifo_wr => wr, busy => fsm_busy);

    fifo_i : entity work.fifo
        generic map (sd => 16, k => 8)
        port map (clk => clk, rst => '0', ce => '1', push => wr, pop => rd,
                  di => tx_data, do => fifo_out, empty => empty, full => full);

    rd <= not empty and not tx_busy;

    tx_i : entity work.uart_tx
        generic map (K => K)
        port map (clk => clk, start => rd, data => fifo_out,
                  busy => tx_busy, tx => tx);

    -- busy: пока кадр не ушёл полностью (последний байт ещё в FIFO/UART тоже busy)
    idle   <= not (fsm_busy or (not empty) or tx_busy);
    led(0) <= not idle;     -- busy
    led(1) <= idle;         -- done / свободен
    led(2) <= settling;
end;

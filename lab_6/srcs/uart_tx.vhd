library ieee;
use ieee.std_logic_1164.all;

entity uart_tx is
    generic (K : std_logic_vector(15 downto 0) := x"0364");
    port (clk, start : in  std_logic;
          data : in  std_logic_vector(7 downto 0);
          busy, tx : out std_logic);
end;

architecture beh of uart_tx is
    type tstate is (idle, start_bit, data_bits, stop_bit);
    signal state, nxt : tstate := idle;
    signal bit_done, rst, tx_nxt : std_logic;
    signal mode : std_logic_vector(1 downto 0);
    signal sreg : std_logic_vector(7 downto 0);
    signal bit_cnt : natural range 0 to 7 := 0;
    signal tx_reg  : std_logic := '1';   -- линия TX в покое = 1 с первого такта после конфигурации
begin
    rst <= '1' when state = idle else '0';

    div_i : entity work.freq
        generic map (K => K)
        port map (CLK => clk, RST => rst, EN => '1', Q => bit_done);

    mode <= "11" when state = idle and start = '1' else
            "01" when state = data_bits and bit_done = '1' else
            "00";

    sreg_i : entity work.us_reg
        generic map (n => 8)
        port map (mode => mode, clk => clk, sil => '0', sir => '0', pi => data, po => sreg);

    process(clk)
    begin
        if rising_edge(clk) then
            state <= nxt;
            tx_reg <= tx_nxt;
            if state /= data_bits then bit_cnt <= 0;
            elsif bit_done = '1' and bit_cnt < 7 then bit_cnt <= bit_cnt + 1;
            end if;
        end if;
    end process;

    process(state, start, bit_done, bit_cnt)
    begin
        nxt <= state;
        case state is
            when idle      => if start = '1'    then nxt <= start_bit; end if;
            when start_bit => if bit_done = '1' then nxt <= data_bits; end if;
            when data_bits => if bit_done = '1' and bit_cnt = 7 then nxt <= stop_bit; end if;
            when stop_bit  => if bit_done = '1' then nxt <= idle; end if;
        end case;
    end process;

    with state select tx_nxt <= '0'     when start_bit,
                                sreg(0) when data_bits,
                                '1'     when others;

    tx   <= tx_reg;
    busy <= not rst;
end;

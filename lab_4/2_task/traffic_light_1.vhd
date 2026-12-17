library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity traffic_light_1 is
    generic (

        SEC_DIV   : natural := 100_000_000;
        BLINK_DIV : natural := 50_000_000
    );
    port (
        CLK          : in  std_logic;
        RST          : in  std_logic;
        MODE         : in  std_logic;
        CAR_SENSOR   : in  std_logic;
        MANUAL_NEXT  : in  std_logic;

        MAIN_RED     : out std_logic;
        MAIN_YELLOW  : out std_logic;
        MAIN_GREEN   : out std_logic;
        SEC_RED      : out std_logic;
        SEC_YELLOW   : out std_logic;
        SEC_GREEN    : out std_logic
    );
end entity;

architecture beh of traffic_light_1 is

    subtype state_t is std_logic_vector(2 downto 0);
    constant S_MAIN_GREEN       : state_t := "000";
    constant S_MAIN_GREEN_BLINK : state_t := "001";
    constant S_MAIN_YELLOW      : state_t := "010";
    constant S_SEC_GREEN        : state_t := "011";
    constant S_SEC_YELLOW       : state_t := "100";

    signal state_reg, state_next : state_t := S_MAIN_GREEN;

    signal sec_square   : std_logic; -- меандр периодом "1 секунда"
    signal sec_square_d : std_logic := '0';
    signal tick_1hz     : std_logic; -- одиночный импульс раз в "секунду"
    signal sec_div_rst  : std_logic; -- сброс секундного делителя при смене фазы

    signal blink_sig    : std_logic; -- готовый меандр 2 Гц
    signal phase_change : std_logic; -- '1' в такте, предшествующем смене состояния


    signal phase_sec : unsigned(3 downto 0) := (others => '0'); 
    signal T2, T3, T6, T10 : std_logic;

    signal extend_sec_green : std_logic := '0';


    signal mode_reg        : std_logic := '0';
    signal manual_next_d   : std_logic := '0';
    signal manual_next_re  : std_logic;

begin


    sec_div_rst <= RST or phase_change;

    u_sec_div : entity work.freq
        generic map ( K => SEC_DIV )
        port map (
            CLK => CLK,
            RST => sec_div_rst,
            EN  => '1',
            Q   => sec_square
        );

    process(CLK)
    begin
        if rising_edge(CLK) then
            if RST = '1' then
                sec_square_d <= '0';
            else
                sec_square_d <= sec_square;
            end if;
        end if;
    end process;

    tick_1hz <= '1' when (sec_square = '0' and sec_square_d = '1') else '0';

    u_blink_div : entity work.freq
        generic map ( K => BLINK_DIV )
        port map (
            CLK => CLK,
            RST => RST,
            EN  => '1',
            Q   => blink_sig
        );


    phase_change <= '1' when state_reg /= state_next else '0';

    process(CLK)
    begin
        if rising_edge(CLK) then
            if RST = '1' then
                phase_sec <= (others => '0');
            elsif phase_change = '1' then
                phase_sec <= (others => '0');
            elsif tick_1hz = '1' then
                if phase_sec /= "1111" then
                    phase_sec <= phase_sec + 1;
                end if;
            end if;
        end if;
    end process;

    T2  <= '1' when (tick_1hz = '1' and phase_sec = 1) else '0';
    T3  <= '1' when (tick_1hz = '1' and phase_sec = 2) else '0';
    T6  <= '1' when (tick_1hz = '1' and phase_sec = 5) else '0';
    T10 <= '1' when (tick_1hz = '1' and phase_sec = 9) else '0';


    process(CLK)
    begin
        if rising_edge(CLK) then
            if RST = '1' or phase_change = '1' then
                extend_sec_green <= '0';
            elsif T3 = '1' then
                extend_sec_green <= CAR_SENSOR;
            end if;
        end if;
    end process;

    process(CLK)
    begin
        if rising_edge(CLK) then
            if RST = '1' then
                manual_next_d <= '0';
            else
                manual_next_d <= MANUAL_NEXT;
            end if;
        end if;
    end process;

    manual_next_re <= MANUAL_NEXT and (not manual_next_d);

    process(CLK)
    begin
        if rising_edge(CLK) then
            if RST = '1' then
                mode_reg <= '0';
            elsif state_reg = S_MAIN_GREEN then
                mode_reg <= MODE;
            end if;
        end if;
    end process;

    process(CLK)
    begin
        if rising_edge(CLK) then
            if RST = '1' then
                state_reg <= S_MAIN_GREEN;
            else
                state_reg <= state_next;
            end if;
        end if;
    end process;


    process(state_reg, mode_reg, CAR_SENSOR, manual_next_re, T2, T3, T6, T10)
    begin
        state_next <= state_reg;

        case state_reg is

            when S_MAIN_GREEN =>
                if mode_reg = '0' then
                    if CAR_SENSOR = '1' or T10 = '1' then
                        state_next <= S_MAIN_GREEN_BLINK;
                    else
                        state_next <= S_MAIN_GREEN;
                    end if;
                else
                    if manual_next_re = '1' then
                        state_next <= S_MAIN_YELLOW;
                    else
                        state_next <= S_MAIN_GREEN;
                    end if;
                end if;

            when S_MAIN_GREEN_BLINK =>

                if T3 = '1' then
                    state_next <= S_MAIN_YELLOW;
                else
                    state_next <= S_MAIN_GREEN_BLINK;
                end if;

            when S_MAIN_YELLOW =>
                if mode_reg = '0' then
                    if T2 = '1' then
                        state_next <= S_SEC_GREEN;
                    else
                        state_next <= S_MAIN_YELLOW;
                    end if;
                else
                    if manual_next_re = '1' then
                        state_next <= S_SEC_GREEN;
                    else
                        state_next <= S_MAIN_YELLOW;
                    end if;
                end if;

            when S_SEC_GREEN =>
                if mode_reg = '0' then

                    if T3 = '1' and CAR_SENSOR = '0' then
                        state_next <= S_SEC_YELLOW;
                    elsif T6 = '1' and extend_sec_green = '1' then
                        state_next <= S_SEC_YELLOW;
                    else
                        state_next <= S_SEC_GREEN;
                    end if;
                else
                    if manual_next_re = '1' then
                        state_next <= S_SEC_YELLOW;
                    else
                        state_next <= S_SEC_GREEN;
                    end if;
                end if;

            when S_SEC_YELLOW =>
                if mode_reg = '0' then
                    if T2 = '1' then
                        state_next <= S_MAIN_GREEN;
                    else
                        state_next <= S_SEC_YELLOW;
                    end if;
                else
                    if manual_next_re = '1' then
                        state_next <= S_MAIN_GREEN;
                    else
                        state_next <= S_SEC_YELLOW;
                    end if;
                end if;

            when others =>
                state_next <= S_MAIN_GREEN;

        end case;
    end process;


    process(state_reg, blink_sig)
    begin
        MAIN_RED    <= '0';
        MAIN_YELLOW <= '0';
        MAIN_GREEN  <= '0';
        SEC_RED     <= '0';
        SEC_YELLOW  <= '0';
        SEC_GREEN   <= '0';

        case state_reg is
            when S_MAIN_GREEN =>
                MAIN_GREEN <= '1';
                SEC_RED    <= '1';

            when S_MAIN_GREEN_BLINK =>
                MAIN_GREEN <= blink_sig;
                SEC_RED    <= '1';

            when S_MAIN_YELLOW =>
                MAIN_YELLOW <= '1';
                SEC_RED     <= '1';

            when S_SEC_GREEN =>
                MAIN_RED  <= '1';
                SEC_GREEN <= '1';

            when S_SEC_YELLOW =>
                MAIN_RED   <= '1';
                SEC_YELLOW <= '1';

            when others =>
                null;
        end case;
    end process;

end architecture;

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity deadlock is
    generic (
        SEC_DIV   : natural := 100_000_000;
        BLINK_DIV : natural := 50_000_000
    );
    Port (
        CLK          : in  STD_LOGIC;
        RST          : in  STD_LOGIC;
        BTN          : in  STD_LOGIC_VECTOR(2 downto 0);
        ADMIN_UNLOCK : in  STD_LOGIC;
        LED_GREEN    : out STD_LOGIC;
        LED_RED      : out STD_LOGIC;
        LED_BLUE     : out STD_LOGIC
    );
end;

architecture beh of deadlock is

    type t_state is (S0, S1, S2, S3, SUCCESS, DEADLOCK);
    signal current_state, next_state : t_state := S0;

    signal error_count : integer range 0 to 3 := 0;
    signal err_inc, err_clr : std_logic;

    signal blue_blink : std_logic := '0';

    signal btn_prev   : std_logic_vector(2 downto 0) := "000";
    signal btn_edge   : std_logic_vector(2 downto 0) := "000";
    signal btn_stable : std_logic_vector(2 downto 0) := "000";

    signal sec_square, sec_1 : std_logic;
    signal sec_square_p : std_logic := '0';
    signal phase_change : std_logic;

    signal phase_sec : unsigned(3 downto 0) := (others => '0');
    signal T5 : std_logic;

    component freq is
    generic (K : natural := 16);
    port (
        CLK : in  std_logic;
        RST : in  std_logic;
        EN  : in  std_logic;
        Q   : out std_logic
    );
    end component;

begin

    process (CLK)
    begin
        if rising_edge(CLK) then
            if RST = '1' then
                btn_prev   <= "000";
                btn_stable <= "000";
            else
                btn_prev   <= BTN;
                btn_stable <= BTN;
            end if;
        end if;
    end process;

    btn_edge <= BTN and (not btn_prev);



    u_sec_div : freq
        generic map ( K => SEC_DIV )
        port map (
            CLK => CLK,
            RST => RST,
            EN  => '1',
            Q   => sec_square
        );

    process (CLK)
    begin
        if rising_edge(CLK) then
            if RST = '1' then
                sec_square_p <= '0';
            else
                sec_square_p <= sec_square;
            end if;
        end if;
    end process;

    sec_1 <= '1' when (sec_square = '0' and sec_square_p = '1') else '0';

    phase_change <= '1' when current_state /= next_state else '0';

    process (CLK)
    begin
        if rising_edge(CLK) then
            if RST = '1' then
                phase_sec <= (others => '0');
            elsif phase_change = '1' then
                phase_sec <= (others => '0');
            elsif sec_1 = '1' then
                if phase_sec /= "1111" then
                    phase_sec <= phase_sec + 1;
                end if;
            end if;
        end if;
    end process;

    T5 <= '1' when (sec_1 = '1' and phase_sec = 4) else '0'; 



    FSM_MEM: process (CLK)
    begin
        if rising_edge(CLK) then
            if RST = '1' then
                current_state <= S0;
            else
                current_state <= next_state;
            end if;
        end if;
    end process;


    process (current_state, btn_edge)
    begin
        err_inc <= '0';
        case current_state is
            when S0 => if btn_edge(0) = '1' or btn_edge(2) = '1' then err_inc <= '1'; end if;
            when S1 => if btn_edge(0) = '1' or btn_edge(1) = '1' then err_inc <= '1'; end if;
            when S2 => if btn_edge(0) = '1' or btn_edge(2) = '1' then err_inc <= '1'; end if;
            when S3 => if btn_edge(0) = '1' or btn_edge(1) = '1' then err_inc <= '1'; end if;
            when others => null; 
        end case;
    end process;

    err_clr <= '1' when (current_state = SUCCESS) or (current_state = DEADLOCK and ADMIN_UNLOCK = '1' and btn_stable(0) = '1')
               else '0';


    ERROR_COUNTER: process (CLK)
    begin
        if rising_edge(CLK) then
            if RST = '1' or err_clr = '1' then
                error_count <= 0;
            elsif err_inc = '1' and error_count < 3 then
                error_count <= error_count + 1;
            end if;
        end if;
    end process;


    process (current_state, btn_edge, error_count, ADMIN_UNLOCK, btn_stable, T5)
    begin
        next_state <= current_state;

        case current_state is

            when S0 =>
                if error_count >= 3 then next_state <= DEADLOCK;
                elsif btn_edge(1) = '1' then next_state <= S1;
                elsif btn_edge(0) = '1' or btn_edge(2) = '1' then next_state <= S0;
                end if;

            when S1 =>
                if error_count >= 3 then next_state <= DEADLOCK;
                elsif btn_edge(2) = '1' then next_state <= S2;
                elsif btn_edge(0) = '1' or btn_edge(1) = '1' then next_state <= S0;
                end if;

            when S2 =>
                if error_count >= 3 then next_state <= DEADLOCK;
                elsif btn_edge(1) = '1' then next_state <= S3;
                elsif btn_edge(0) = '1' or btn_edge(2) = '1' then next_state <= S0;
                end if;

            when S3 =>
                if error_count >= 3 then next_state <= DEADLOCK;
                elsif btn_edge(2) = '1' then next_state <= SUCCESS;
                elsif btn_edge(0) = '1' or btn_edge(1) = '1' then next_state <= S0;
                end if;

            when SUCCESS =>
                if T5 = '1' then next_state <= S0;
                end if;

            when DEADLOCK =>
                if ADMIN_UNLOCK = '1' and btn_stable(0) = '1' then next_state <= S0;
                end if;

            when others => next_state <= S0;
        end case;
    end process;

    u_blink_div : freq
        generic map ( K => BLINK_DIV )
        port map (
            CLK => CLK,
            RST => RST,
            EN  => '1',
            Q   => blue_blink
        );

    process (current_state, blue_blink)
    begin
        LED_GREEN <= '0';
        LED_RED   <= '0';
        LED_BLUE  <= '0';

        case current_state is
            when S0 | S1 | S2 | S3 =>
                LED_BLUE <= blue_blink;

            when SUCCESS =>
                LED_GREEN <= '1';

            when DEADLOCK =>
                LED_RED <= '1';

            when others =>
                LED_BLUE <= blue_blink;
        end case;
    end process;

end;

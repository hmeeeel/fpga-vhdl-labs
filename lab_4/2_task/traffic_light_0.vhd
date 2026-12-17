library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity traffic_light_0 is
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

architecture beh of traffic_light_0 is

    signal S2, S1, S0    : std_logic := '0';
    signal S2n, S1n, S0n : std_logic;

    signal C, N, sec_square, sec_1, sec_div_rst, BLINK, phase_change: std_logic;
    signal M, manual_next_d, sec_square_p : std_logic := '0';

    signal phase_sec : unsigned(3 downto 0) := (others => '0');
    signal T2, T3, T6, T10 : std_logic;

    signal C_N : std_logic := '0';

component freq is 
generic (
        K : natural := 16
    );
    port (
        CLK : in  std_logic;
        RST : in  std_logic;
        EN  : in  std_logic;
        Q   : out std_logic
    );
end component;
begin

    C <= CAR_SENSOR;

    process (clk)
    begin
        if rising_edge(CLK) then
            if RST = '1' then manual_next_d <= '0';
            else manual_next_d <= MANUAL_NEXT;
            end if;
        end if;
    end process;

    N <= MANUAL_NEXT and (not manual_next_d);

    process (clk)
    begin
        if rising_edge(CLK) then if RST = '1' then M <= '0';
            elsif (not S2 and not S1 and not S0) = '1' then M <= MODE;
            end if;
        end if;
    end process;


    phase_change <= (S2 xor S2n) or (S1 xor S1n) or (S0 xor S0n); -- не совп 1 
    --phase_change <= '1' when state_reg /= state_next else '0';

    sec_div_rst <= RST or phase_change;

    u_sec_div : freq -- f_out = f_CLK / K
        generic map ( K => SEC_DIV )
        port map (
            CLK => CLK,
            RST => sec_div_rst,
            EN  => '1',
            Q   => sec_square -- 0 1 0
        );

    process (clk)
    begin
        if rising_edge(CLK) then if RST = '1' then sec_square_p <= '0';
            else sec_square_p <= sec_square;
            end if;
        end if;
    end process;

    sec_1 <= '1' when (sec_square = '0' and sec_square_p = '1') else '0'; -- из1 в 0 

    u_blink_div : freq
        generic map ( K => BLINK_DIV )
        port map (
            CLK => CLK,
            RST => RST,
            EN  => '1',
            Q   => BLINK
        );

    process (clk)
    begin
        if rising_edge(CLK) then
            if RST = '1' then phase_sec <= (others => '0');
            elsif phase_change = '1' then phase_sec <= (others => '0');
            elsif sec_1 = '1' then
                if phase_sec /= "1111" then
                    phase_sec <= phase_sec + 1;
                end if;
            end if;
        end if;
    end process;

    T2  <= '1' when (sec_1 = '1' and phase_sec = 1) else '0';
    T3  <= '1' when (sec_1 = '1' and phase_sec = 2) else '0';
    T6  <= '1' when (sec_1 = '1' and phase_sec = 5) else '0';
    T10 <= '1' when (sec_1 = '1' and phase_sec = 9) else '0';

-- в t3 до t6 
    process (clk)
    begin
        if rising_edge(CLK) then
            if RST = '1' or phase_change = '1' then C_N <= '0';
            elsif T3 = '1' then C_N <= C;
            end if;
        end if;
    end process;

    process (clk)
    begin
        if rising_edge(CLK) then
            if RST = '1' then S2 <= '0'; S1 <= '0'; S0 <= '0';
            else S2 <= S2n; S1 <= S1n; S0 <= S0n;
            end if;
        end if;
    end process;


S2n <= (not S2 and S1 and S0 and not M and not C and T3) or
            (not S2 and S1 and S0 and not M and C and T6) or
            (S2 and not S1 and not S0 and not M and not T2) or
            (not S2 and S1 and S0 and M and N) or
            (S2 and not S1 and not S0 and M and not N);

S1n<=
            (not S2 and not S1 and S0 and not M and T3) or
            (not S2 and S1 and not S0 and not M and NOT T2) or
            (not S2 and S1 and not S0 and not M and T2) or
            (not S2 and S1 and S0 and not M and C and not T6) or
            (not S2 and not S1 and not S0 and M and N) or
            (not S2 and S1 and not S0 and M and not N) or

            (not s2 and s1 and not s0 and m and n ) or
            (not s2 and s1 and s0 and m and not n ) or
            (not s2 and s1 and s0 and not m and c and not t3);

S0n <= (not S2 and not S1 and not S0 and not M and not C and t10) or
            (not S2 and not S1 and not S0 and not M and C) or
            (not S2 and not S1 and  S0 and not M and not t3) or
            (not s2 and s1 and not s0 and not m and t2) or
            (not s2 and s1 and s0 and not m and c and not t6) or
            (not s2 and s1 and not s0 and m and n ) or
            (not s2 and s1 and s0 and m and not n ) or
            (not s2 and s1 and s0 and not m and not c and not t3);--

    MAIN_RED <= (not s2 and s1 and s0) or (s2 and not s1 and not s0);

    MAIN_YELLOW <= not S2 and S1 and not S0;

    MAIN_GREEN <= (not S2 and not S1 and not S0) or
                  (not S2 and not S1 and S0 and BLINK);

    SEC_RED <= not S2 and (not S0 or not S1);

    SEC_YELLOW <= S2 and not S1 and not S0;

    SEC_GREEN <= not S2 and S1 and S0;

end architecture;

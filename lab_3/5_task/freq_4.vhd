library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

entity top is
    generic (
        K : natural := 16
    );
    port (
        CLK : in  std_logic;
        RST : in  std_logic;
        EN  : in  std_logic;
        Q   : out std_logic
    );
end;

architecture Behavioral of top is

    constant k_t : natural := K/2; -- 8
    constant cnt : natural := natural(ceil(log2(real(k_t)))) - 1; -- 3
    signal cnt_prev, cnt_nxt : std_logic_vector(cnt downto 0) := (others => '0');

    signal q_prev   : std_logic := '0';
    signal q_nxt    : std_logic := '0';
begin

    process(CLK)
    begin
        if rising_edge(CLK) then
            if RST = '1' then
                cnt_prev <= (others => '0');
                q_prev   <= '0';
            else
                cnt_prev <= cnt_nxt;
                q_prev   <= q_nxt;
            end if;
        end if;
    end process;

    process(cnt_prev, q_prev, EN)
    begin
        cnt_nxt <= cnt_prev;
        q_nxt   <= q_prev;

        if EN = '1' then
            if (unsigned(cnt_prev)) = K/2 - 1 then
                cnt_nxt <= (others => '0');
                q_nxt   <= not q_prev;
            else
                cnt_nxt <= std_logic_vector(unsigned(cnt_prev) + 1);
            end if;
        end if;
    end process;

    Q <= q_prev;

end;

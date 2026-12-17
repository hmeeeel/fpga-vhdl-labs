library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

entity clk_divider is
    generic (
        K : natural := 10
    );
    port (
        CLK : in  std_logic;
        RST : in  std_logic;
        EN  : in  std_logic;
        Q   : out std_logic
    );
end;

architecture beh of clk_divider is

    signal q_reg : std_logic := '0';
    
  --  constant k_t    : natural := K/2;
  --  constant cnt : natural := natural(ceil(log2(real(k_t))))-1;


    signal cnt_prev : natural range 0 to k/2 - 1;
    signal cnt_nxt  : natural range 0 to k/2 - 1;
    signal q_prev   : std_logic := '0';
    signal q_nxt    : std_logic := '0';
begin

    process(CLK)
    begin
        if rising_edge(CLK) then
            if RST = '1' then
                cnt_prev <= 0;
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
            if cnt_prev = K/2 - 1 then
                cnt_nxt <= 0;
                q_nxt   <= not q_prev;
            else
                cnt_nxt <= cnt_prev + 1;
            end if;
        end if;
    end process;

    Q <= q_prev;

end;

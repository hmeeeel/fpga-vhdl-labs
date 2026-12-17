library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity freq is
    generic (K : std_logic_vector := x"00000364"); -- Дел = частота / скорость -1 = 100 М / 115200 -1 = 867
    port (CLK : in  std_logic;
          RST : in  std_logic;
          EN  : in  std_logic;
          Q   : out std_logic);
end;

architecture beh of freq is
    constant K_V  : unsigned(K'length - 1 downto 0) := unsigned (K); -- 8
   -- constant HALF : unsigned(K'length - 2 downto 0) := unsigned(K_V(K_V'high downto 1)); -- 7 -LSB== /2   -- K/2
    signal cnt_prev, cnt_nxt : unsigned(K_V'range) := (others => '0');
    signal q_prev, q_nxt: std_logic := '0';

begin

    process(CLK)
    begin
        if rising_edge(CLK) then
            if RST = '1' then cnt_prev <= (others => '0');
            else cnt_prev <= cnt_nxt;
            end if;
        end if;
    end process;

    process(cnt_prev, q_prev, EN)
    begin
        cnt_nxt <= cnt_prev;
        q_nxt   <=  '0';

        if EN = '1' then
            if cnt_prev + 1 >= K_V then
                cnt_nxt <= (others => '0');
                q_nxt   <= '1';
            else
                cnt_nxt <= cnt_prev + 1;
            end if;
        end if;
    end process;

    Q <= q_nxt;

end;

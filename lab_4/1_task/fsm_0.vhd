library ieee;
use ieee.std_logic_1164.all;

entity fsm_0 is
    port (
        CLK : in  std_logic;
        RST : in  std_logic;
        EN  : in  std_logic;
        Q   : out std_logic_vector(3 downto 0)
    );
end;

architecture beh of fsm_0 is
    type t_states is (S0, S1, S2, S3, S4, S5, S6, S7, S8, S9);
    signal nxt_state : t_states;

   -- attribute fsm_encoding : string;
   -- attribute fsm_encoding of cur_state : signal is "sequential";

    signal cur_state : t_states := S0;


begin

    FSM_Delta : process(cur_state)
    begin
            case cur_state is
                when S0 => nxt_state <= S1;
                when S1 => nxt_state <= S2;
                when S2 => nxt_state <= S3;
                when S3 => nxt_state <= S4;
                when S4 => nxt_state <= S5;
                when S5 => nxt_state <= S6;
                when S6 => nxt_state <= S7;
                when S7 => nxt_state <= S8;
                when S8 => nxt_state <= S9;
                when S9 => nxt_state <= S0;
                when others => nxt_state <= S0;
            end case;
    end process;

    FSM_MEM : process(CLK)
    begin
        if rising_edge(CLK) then
            if RST = '1' then
                cur_state <= S0;
            elsif EN = '1' then
                cur_state <= nxt_state;
            end if;
        end if;
    end process;


   -- 1011 1111 1110 1010 1011 1100 1101 1011 1011 1010
    -- B -> F -> D -> A -> B -> C -> E -> B -> D -> A
    -- S0  S1   S2    S3   S4   S5   S6   S7   S8   S9
    FSM_Lambda : process(cur_state)
    begin
        case cur_state is
            when S0 | S4 | S7 => Q <= "1011";
            when S1           => Q <= "1111";
            when S2 | S8      => Q <= "1101";
            when S3 | S9      => Q <= "1010";
            when S5           => Q <= "1100";
            when S6           => Q <= "1110";
            when others       => Q <= "0000";
        end case;
    end process;
end;
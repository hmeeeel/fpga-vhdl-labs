library ieee;
use ieee.std_logic_1164.all;

entity lift is
    generic (N : natural := 4);
    port (
        CLK                : in  std_logic;
        RST                : in  std_logic;
        CALL               : in  std_logic_vector(N downto 1); --активный высокий уровень, кнопки внутри кабины
        FLOOR_SENSOR       : in  std_logic_vector(N downto 1);--датчик положения на этаже
        DOOR_OPEN_SENSOR   : in  std_logic;
        DOOR_CLOSED_SENSOR : in  std_logic;
        TIMEOUT            : in  std_logic;
        MOTOR_UP           : out std_logic;
        MOTOR_DOWN         : out std_logic;
        DOOR_OPEN_CMD      : out std_logic;
        DOOR_CLOSE_CMD     : out std_logic
    );
end;
--FLOOR_SENSOR только для улучшения = имитация прибытия
-- call для того чтобы заполнить кто нажал = вызов 
architecture beh of lift is
    type main_state_t is (IDLE, MOVE, OPEN_ST, WAIT_ST, CLOSE_ST);
    signal state, next_state : main_state_t;
    signal call_reg : std_logic_vector(4 downto 1);

    signal dir, next_dir : std_logic;

    signal has_call, arrived, calls_above, calls_below  : std_logic;
    signal call_prev : std_logic_vector(4 downto 1);
    signal call_pulse : std_logic_vector(4 downto 1);
begin
process (CLK, RST)
begin
    if RST = '1' then
        call_prev <= (others => '0');
    elsif rising_edge(CLK) then
        call_prev <= CALL;
    end if;
end process;

call_pulse <= CALL and not call_prev;  -- 1 только на передн фронте

    process (CLK, RST)
    begin
        if RST = '1' then call_reg <= (others => '0');
        elsif rising_edge(CLK) then
            for i in 1 to N loop
               -- if CALL(i) = '1' then call_reg(i) <= '1'; -- на каждом такте защелкивается => поэтому сл миг - MOVE -> OPEN_ST 
                if call_pulse(i) = '1' then call_reg(i) <= '1';
                elsif state = OPEN_ST and FLOOR_SENSOR(i) = '1' then
                    call_reg(i) <= '0';
                end if;
            end loop;
        end if;
    end process;

   -- has_call <= call_reg(1) or call_reg(2) or call_reg(3) or call_reg(4);
    process (call_reg)
        variable v_has_call : std_logic;
    begin
        v_has_call := '0';
        for i in 1 to N loop
            if call_reg(i) = '1' then
                v_has_call := '1';
            end if;
        end loop;
        has_call <= v_has_call;
    end process;
    
-- совп с целевым 
  --  arrived <= (FLOOR_SENSOR(1) and call_reg(1)) or (FLOOR_SENSOR(2) and call_reg(2)) or
  --             (FLOOR_SENSOR(3) and call_reg(3)) or (FLOOR_SENSOR(4) and call_reg(4));

   -- calls_above <= (FLOOR_SENSOR(1) and (call_reg(2) or call_reg(3) or call_reg(4))) or
    --               (FLOOR_SENSOR(2) and (call_reg(3) or call_reg(4))) or (FLOOR_SENSOR(3) and  call_reg(4));

    --calls_below <= (FLOOR_SENSOR(4) and (call_reg(1) or call_reg(2) or call_reg(3))) or
    --               (FLOOR_SENSOR(3) and (call_reg(1) or call_reg(2))) or (FLOOR_SENSOR(2) and  call_reg(1));

    process (FLOOR_SENSOR, call_reg)
        variable v_arrived : std_logic;
    begin
        v_arrived := '0';
        for i in 1 to N loop
            if FLOOR_SENSOR(i) = '1' and call_reg(i) = '1' then
                v_arrived := '1';
            end if;
        end loop;
        arrived <= v_arrived;
    end process;
    
    process (FLOOR_SENSOR, call_reg)
        variable v_above, v_below : std_logic;
    begin
        v_above := '0';
        v_below := '0';
        for i in 1 to N loop
            if FLOOR_SENSOR(i) = '1' then
                for j in i + 1 to N loop
                    if call_reg(j) = '1' then
                        v_above := '1';
                    end if;
                end loop;
                for j in 1 to i - 1 loop
                    if call_reg(j) = '1' then
                        v_below := '1';
                    end if;
                end loop;
            end if;
        end loop;
        calls_above <= v_above;
        calls_below <= v_below;
    end process;
    
    
    process (dir, calls_above, calls_below)
    begin
        next_dir <= dir;
        if dir = '1' then
            if calls_above = '0' and calls_below = '1' then
                next_dir <= '0';
            end if;
        else
            if calls_below = '0' and calls_above = '1' then
                next_dir <= '1';
            end if;
        end if;
    end process;

    process (CLK, RST)
    begin
        if RST = '1' then dir <= '1';
        elsif rising_edge(CLK) then
            if (state = IDLE and has_call = '1') or
               (state = WAIT_ST and TIMEOUT = '1' and has_call = '1') then
                dir <= next_dir;
            end if;
        end if;
    end process;


    process (state, has_call, arrived, DOOR_OPEN_SENSOR, TIMEOUT, DOOR_CLOSED_SENSOR)
    begin
        next_state <= state;
        case state is
            when IDLE =>
                if has_call = '1' then
                    next_state <= MOVE;
                end if;

            when MOVE =>
                if arrived = '1' then
                    next_state <= OPEN_ST;
                end if;

            when OPEN_ST =>
                if DOOR_OPEN_SENSOR = '1' then
                    next_state <= WAIT_ST;
                end if;

            when WAIT_ST =>
                if TIMEOUT = '1' then
                    next_state <= CLOSE_ST;
                end if;

            when CLOSE_ST =>
                if DOOR_CLOSED_SENSOR = '1' then
                    next_state <= IDLE;
                end if;
        end case;
    end process;

        process (CLK, RST)
    begin
        if RST = '1' then state <= IDLE;
        elsif rising_edge(CLK) then state <= next_state;
        end if;
    end process;


    DOOR_OPEN_CMD  <= '1' when state = OPEN_ST  else '0';
    DOOR_CLOSE_CMD <= '1' when state = CLOSE_ST else '0';

    MOTOR_UP   <= '1' when (state = MOVE and dir = '1') else '0';
    MOTOR_DOWN <= '1' when (state = MOVE and dir = '0') else '0';

end;

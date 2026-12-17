library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_lfsr_g is
end tb_lfsr_g;

architecture sim of tb_lfsr_g is

    component lfsr_g
        generic (
            POLY: std_logic_vector := x"8E";
            N: natural := 8
        );
        port (
            CLK, CLR, EN  : in  std_logic;
            Din  : in  std_logic_vector (N-1 downto 0);
            Dout : out std_logic_vector (N-1 downto 0)
        );
    end component;

    constant CLK_PERIOD : time := 10 ns;

    signal clk  : std_logic := '0';
    signal clr  : std_logic := '0';
    signal en   : std_logic := '0';
    signal din  : std_logic_vector(7 downto 0) := (others => '0');
    signal dout : std_logic_vector(7 downto 0);

    type state_array is array (0 to 254) of std_logic_vector(7 downto 0);

begin

    clk <= not clk after CLK_PERIOD/2;

    uut : lfsr_g
        port map (
            CLK  => clk,
            CLR  => clr,
            EN   => en,
            Din  => din,
            Dout => dout
        );

    stimulus : process
        variable states : state_array;
        variable duplicate : boolean;
        variable first_state : std_logic_vector(7 downto 0);
    begin

        clr <= '1';
        en  <= '0';
        wait until rising_edge(clk);

        clr <= '0';
        en  <= '1';

        wait until rising_edge(clk);
        first_state := dout;

        assert first_state = "00011101"
        severity error;

        for i in 0 to 254 loop
            wait until rising_edge(clk);
            states(i) := dout;
        end loop;


        assert dout = first_state
        report "-"
        severity error;

        for i in 0 to 254 loop
            duplicate := false;

            for j in i+1 to 254 loop
                if states(i) = states(j) then
                    duplicate := true;
                end if;
            end loop;

            assert not duplicate
            report "--"
            severity error;
        end loop;

        report "++"
        severity note;

        report "Simulation finished"
        severity failure;

    end process;

end sim;
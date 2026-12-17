library ieee;
use ieee.std_logic_1164.all;

entity top is
    Generic( N : natural := 8);
    Port(
        CLK, CLR, EN : in  std_logic;
        DI : in  std_logic_vector(N-1 downto 0);
        DO : out std_logic_vector(N-1 downto 0)
    );
End;

architecture Behavioral of top is
component fdce is
    port (
        D, CLR, LD, clk_i : in std_logic;
        Q : out std_logic
    );
end component;
begin
    gen : for i in 0 to n-1 generate
        reg : fdce port map (clk_i => CLK, CLR => CLR, LD => EN, D => DI(i), Q => DO(i));
    end generate;

end Behavioral;

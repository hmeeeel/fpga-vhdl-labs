library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity puf_inv is
    generic (N_BYTES : natural := 1024;
             SIM     : boolean := false); 
    port (addr : in  unsigned(9 downto 0);
          data : out std_logic_vector(7 downto 0));
end;

architecture beh of puf_inv is
    signal s0, s1 : std_logic_vector(8*N_BYTES - 1 downto 0);
    attribute dont_touch : string;
    attribute dont_touch of s0, s1 : signal is "true";

    type tbytes is array (0 to N_BYTES - 1) of std_logic_vector(7 downto 0);
    signal bytes : tbytes;
begin
    gen_cell : for i in 0 to 8*N_BYTES - 1 generate
        gen_hw : if not SIM generate
            s0(i) <= not s1(i);
            s1(i) <= not s0(i);
        end generate;

        gen_sim : if SIM generate
            constant B : unsigned(7 downto 0) := to_unsigned((i / 8) mod 256, 8); --N = N mod 256
        begin
            s0(i) <= B(i mod 8);
        end generate;
    end generate;

    gen_byte : for i in 0 to N_BYTES - 1 generate
        bytes(i) <= s0(8*i + 7 downto 8*i);
    end generate;

    data <= bytes(to_integer(addr));
end;

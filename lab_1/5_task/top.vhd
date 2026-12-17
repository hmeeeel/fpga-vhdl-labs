library ieee;
use ieee.std_logic_1164.all;

entity top is
    port (
        sw_i : in std_logic_vector (15 downto 0);
        led_o : out std_logic_vector (15 downto 0)
    );
end;

architecture behavior of top is 
    component rol3L
        port(
            i0 : in std_logic_vector (15 downto 10);
            y : out std_logic_vector (15 downto 10)
        );
    end component;
    
    component xor2 
        port (
            i0, i1 : in std_logic_vector (15 downto 10);
            y : out std_logic_vector (15 downto 10) 
        );
    end component;

    component nand2 
        port (
            i0, i1 : in std_logic_vector (15 downto 10);
            y : out std_logic_vector (15 downto 10) 
        );
    end component;
    
    component CLASubber   
        port (
            a, b : in std_logic_vector (15 downto 10);
            s8bit : out std_logic_vector (7 downto 0)
        );
    end component;
    
    component RCS
        port (
            a, b  : in  std_logic_vector (15 downto 10);
            s     : out std_logic_vector (7 downto 0)
        );
    end component;
    
    component and2
        port (
            i0, i1 : in std_logic_vector (15 downto 10);
            y : out std_logic_vector (15 downto 10) 
        );
    end component;
    
    component or2
        port (
            i0, i1 : in std_logic_vector (15 downto 10);
            y : out std_logic_vector (15 downto 10) 
        );
    end component;
    
    component concat
        port (
            i0 : in std_logic_vector (15 downto 10);
            y : out std_logic_vector (15 downto 8)
        );
    end component;

    signal sel : std_logic_vector (3 downto 0);
    signal res_sub, res : std_logic_vector(7 downto 0);
    signal res_sel_0, res_sel_1, res_sel_2, res_sel_3, result : std_logic_vector(5 downto 0);
    
    signal res_rol, res_xor, res_nand, res_sub_6 : std_logic_vector(5 downto 0);
    
    signal sel_0, sel_1, sel_2, sel_3, res_or_0, res_or_1  : std_logic_vector (5 downto 0); 
    signal num_1, num_2 : std_logic_vector (15 downto 10);

begin
    num_1 <= sw_i(15 downto 10);
    num_2 <= sw_i(9 downto 4);
    
  --  subberAB : CLASubber  port map (a, b, res_sub); 
    subberAB : RCS port map (a => num_1, b => num_2, s => res_sub);
    rolA3L : rol3L port map (i0 => num_1, y => res_rol);
    xorAB :  xor2 port map (i0 => num_1, i1 => num_2, y => res_xor);
    nandAB : nand2 port map (i0 => num_1, i1 => num_2, y => res_nand);

  --  sel <= sw_i(3 downto 0);
  --  with sel select 
  --  led_o (7 downto 0) <=  "00" & res_nand  when "1000", 
  --                          res_sub         when "0100",
  --                         "00" & res_rol   when "0010", 
  --                         "00" & res_xor   when "0001", 
  --                         "00000000"       when others;
  
    sel_0 <= (others => sw_i(0));
    sel_1 <= (others => sw_i(1));
    sel_2 <= (others => sw_i(2)); 
    sel_3 <= (others => sw_i(3));
    and_sel_0 : and2 port map (i0 => res_nand,  i1 => sel_3, y => res_sel_0);
    and_sel_1 : and2 port map (i0 => res_sub_6, i1 => sel_2, y => res_sel_1);
    and_sel_2 : and2 port map (i0 => res_rol,   i1 => sel_1, y => res_sel_2);
    and_sel_3 : and2 port map (i0 => res_xor,   i1 => sel_0, y => res_sel_3);
    
    or_0 : or2 port map (i0 => res_sel_0, i1 => res_sel_1, y => res_or_0);
    or_1 : or2 port map (i0 => res_sel_2, i1 => res_sel_3, y => res_or_1);
    or_2 : or2 port map (i0 => res_or_0,  i1 => res_or_1,  y => result);

  --  concat_res_1 : concat port map (i0 => result, y => res);
    
    led_o (15 downto 10) <= result;
    led_o (7 downto 0) <= (others => '0'); 
end;



library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_de1_soc_top is
end tb_de1_soc_top;

architecture Behavioral of tb_de1_soc_top is

    component de1_soc_top
        Port (
            SW   : in  STD_LOGIC_VECTOR(9 downto 0);
            KEY  : in  STD_LOGIC_VECTOR(2 downto 0);
            LEDR : out STD_LOGIC_VECTOR(9 downto 0)
        );
    end component;

    signal t_SW   : STD_LOGIC_VECTOR(9 downto 0) := (others => '0');
    signal t_KEY  : STD_LOGIC_VECTOR(2 downto 0) := (others => '1'); 
    signal t_LEDR : STD_LOGIC_VECTOR(9 downto 0);

    constant clk_period : time := 20 ns;

begin

    UUT: de1_soc_top port map (
          SW   => t_SW,
          KEY  => t_KEY,
          LEDR => t_LEDR
        );

    stim_proc: process
    begin		
        wait for 100 ns;

        ---------------------------------------------------------
        -- KROK 1: Wprowadzamy ARG1 = 0x000F (0000000000001111)
        ---------------------------------------------------------
        t_SW(9) <= '0';            
        t_SW(7 downto 0) <= x"0F"; 
        wait for clk_period;
        t_KEY(0) <= '0';           
        wait for clk_period;
        t_KEY(0) <= '1';           
        wait for 50 ns;

        ---------------------------------------------------------
        -- KROK 2: Wprowadzamy ARG2 = 0x0001
        ---------------------------------------------------------
        t_SW(9) <= '0';            
        t_SW(7 downto 0) <= x"01"; 
        wait for clk_period;
        t_KEY(1) <= '0';           
        wait for clk_period;
        t_KEY(1) <= '1';           
        wait for 50 ns;

        ---------------------------------------------------------
        -- KROK 3: Wybór operacji ADD (op_code = "001") -> Wynik: 16 (0x0010)
        ---------------------------------------------------------
        t_SW(2 downto 0) <= "001"; 
        wait for clk_period;
        t_KEY(2) <= '0';           
        wait for clk_period;
        t_KEY(2) <= '1';           
        wait for 100 ns;

        ---------------------------------------------------------
        -- KROK 4: NOWY TEST - Wybór operacji NOT dla ARG1 (op_code = "101")
        -- ARG1 wynosi 0x000F. Wynik NOT powinien dać 0xFFF0.
        -- Ostatnie 4 bity wyniku będą zerami, więc na LEDR(3..0) zobaczymy zgaszone diody.
        -- Bit znaku (LEDR(7)) powinien stać się '1', bo najwyższy bit wyniku (15) będzie wynosił '1'.
        ---------------------------------------------------------
        t_SW(2 downto 0) <= "101"; 
        wait for clk_period;
        t_KEY(2) <= '0';           
        wait for clk_period;
        t_KEY(2) <= '1';           
        wait for 100 ns;

        ---------------------------------------------------------
        -- KROK 5: NOWY TEST - Wybór operacji NOP (op_code = "110")
        -- Wynik powinien bez zmian zwrócić ARG1 czyli 0x000F.
        -- Diody LEDR(3..0) ponownie zaświecą się (wartość binarna 1111).
        ---------------------------------------------------------
        t_SW(2 downto 0) <= "110"; 
        wait for clk_period;
        t_KEY(2) <= '0';           
        wait for clk_period;
        t_KEY(2) <= '1';           
        
        wait; 
   end process;

end Behavioral;
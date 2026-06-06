library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity de1_soc_top is
    Port (
        SW      : in  STD_LOGIC_VECTOR(9 downto 0);  
        KEY     : in  STD_LOGIC_VECTOR(2 downto 0);  
        LEDR    : out STD_LOGIC_VECTOR(9 downto 0);
		  HEX0, HEX1, HEX2, HEX3 : out STD_LOGIC_VECTOR(6 downto 0)
    );
end de1_soc_top;

architecture Structural of de1_soc_top is

    component alu_module is
        Port (
            arg1     : in  STD_LOGIC_VECTOR(15 downto 0);
            arg2     : in  STD_LOGIC_VECTOR(15 downto 0);
            op_code  : in  STD_LOGIC_VECTOR(3 downto 0);
            wynik    : out STD_LOGIC_VECTOR(15 downto 0);
            flag_C   : out STD_LOGIC;
            flag_Z   : out STD_LOGIC;
            flag_S   : out STD_LOGIC;
            flag_P   : out STD_LOGIC
        );
    end component;
	 
	 component hex_decoder is
        Port ( 
            hex_digit : in  STD_LOGIC_VECTOR (3 downto 0);
            seg       : out STD_LOGIC_VECTOR (6 downto 0)
        );
    end component;

    signal r_arg1    : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
    signal r_arg2    : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
    signal r_op_code : STD_LOGIC_VECTOR(3 downto 0)  := (others => '0');
    
    signal w_wynik    : STD_LOGIC_VECTOR(15 downto 0);
    signal w_c, w_z, w_s, w_p : STD_LOGIC;

begin

    -- KEY(0) zatrzaskuje argument 1 (Starszy lub młodszy bajt zależnie od SW(9))
    process(KEY(0))
    begin
        if falling_edge(KEY(0)) then
            if SW(9) = '0' then
                r_arg1(7 downto 0)  <= SW(7 downto 0);  
            else
                r_arg1(15 downto 8) <= SW(7 downto 0);  
            end if;
        end if;
    end process;

    -- KEY(1) zatrzaskuje argument 2 (Starszy lub młodszy bajt zależnie od SW(9))
    process(KEY(1))
    begin
        if falling_edge(KEY(1)) then
            if SW(9) = '0' then
                r_arg2(7 downto 0)  <= SW(7 downto 0);  
            else
                r_arg2(15 downto 8) <= SW(7 downto 0);  
            end if;
        end if;
    end process;

    -- KEY(2) zatrzaskuje kod operacji
    process(KEY(2))
    begin
        if falling_edge(KEY(2)) then
            r_op_code <= SW(3 downto 0); 
        end if;
    end process;

    -- Instancja ALU
    ALU_INST : alu_module
        port map (
            arg1     => r_arg1,
            arg2     => r_arg2,
            op_code  => r_op_code,
            wynik    => w_wynik,
            flag_C   => w_c,
            flag_Z   => w_z,
            flag_S   => w_s,
            flag_P   => w_p
        );
		
    -- Mapowanie wyjść
    LEDR(9) <= w_c; 
    LEDR(8) <= w_z; 
    LEDR(7) <= w_s; 
    LEDR(6) <= w_p; 
	 LEDR(5 downto 0) <= (others => '0');
	 HEX0_DISP : hex_decoder port map(hex_digit => w_wynik(3 downto 0),   seg => HEX0);
    HEX1_DISP : hex_decoder port map(hex_digit => w_wynik(7 downto 4),   seg => HEX1);
    HEX2_DISP : hex_decoder port map(hex_digit => w_wynik(11 downto 8),  seg => HEX2);
    HEX3_DISP : hex_decoder port map(hex_digit => w_wynik(15 downto 12), seg => HEX3);
	
end Structural;

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity hex_decoder is
    Port ( 
        hex_digit : in  STD_LOGIC_VECTOR (3 downto 0); -- 4-bitowe wejście
        seg       : out STD_LOGIC_VECTOR (6 downto 0)  -- Wyjście na 7 segmentów
    );
end hex_decoder;

architecture Behavioral of hex_decoder is
begin
    -- Wyświetlacze na płytce DE1-SoC są sterowane negatywowo (Common Anode):
    -- '0' oznacza włączenie segmentu, '1' oznacza zgaszenie segmentu.
    -- Kolejność linii w wektorze seg to zazwyczaj: (g, f, e, d, c, b, a)
    process(hex_digit)
    begin
        case hex_digit is
            when "0000" => seg <= "1000000"; -- '0'
            when "0001" => seg <= "1111001"; -- '1'
            when "0010" => seg <= "0100100"; -- '2'
            when "0011" => seg <= "0110000"; -- '3'
            when "0100" => seg <= "0011001"; -- '4'
            when "0101" => seg <= "0010010"; -- '5'
            when "0110" => seg <= "0000010"; -- '6'
            when "0111" => seg <= "1111000"; -- '7'
            when "1000" => seg <= "0000000"; -- '8'
            when "1001" => seg <= "0010000"; -- '9'
            when "1010" => seg <= "0001000"; -- 'A'
            when "1011" => seg <= "0000011"; -- 'b'
            when "1100" => seg <= "1000110"; -- 'C'
            when "1101" => seg <= "0100001"; -- 'd'
            when "1110" => seg <= "0000110"; -- 'E'
            when "1111" => seg <= "0001110"; -- 'F'
            when others => seg <= "1111111"; -- Wszystkie segmenty zgaszone
        end case;
    end process;
end Behavioral;
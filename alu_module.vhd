library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu_module is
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
end alu_module;

architecture Behavioral of alu_module is
begin
    process(arg1, arg2, op_code)
        variable v_arg1   : unsigned(16 downto 0);
        variable v_arg2   : unsigned(16 downto 0);
        variable v_wynik  : unsigned(16 downto 0);
        variable v_parity : std_logic;
    begin
        v_arg1 := unsigned('0' & arg1);
        v_arg2 := unsigned('0' & arg2);
        
        v_wynik := (others => '0');
        flag_C  <= '0';

        case op_code is
            -- 1. MOV
            when "0000" => 
                v_wynik := v_arg2;
                flag_C  <= '0';
                
            -- 2. ADD
            when "0001" => 
                v_wynik := v_arg1 + v_arg2;
                flag_C  <= v_wynik(16);
                
            -- 3. SUB
            when "0010" => 
                v_wynik := v_arg1 - v_arg2;
                flag_C  <= v_wynik(16);
                
            -- 4. INC
            when "0011" => 
                v_wynik := v_arg1 + 1;
                flag_C  <= v_wynik(16);
                
            -- 5. NEG
            when "0100" => 
                v_wynik := unsigned(to_signed(0, 17) - signed('0' & arg1));
                flag_C  <= v_wynik(16);
                
            -- 6. NOT (Nowy rozkaz: Negacja bitowa Y = not BB)
            when "0101" =>
                v_wynik := '0' & (not unsigned(arg1));
                flag_C  <= '0'; -- Negacja bitowa nie generuje przeniesienia
                
            -- 7. NOP (Nowy rozkaz: No Operation - brak zmian, zwraca arg1)
            when "0110" =>
                v_wynik := v_arg1;
                flag_C  <= '0';
                
            when others =>
                v_wynik := (others => '0');
                flag_C  <= '0';
        end case;

        wynik <= std_logic_vector(v_wynik(15 downto 0));

        -- Ustawianie Flagi Z (Zero)
        if v_wynik(15 downto 0) = x"0000" then
            flag_Z <= '1';
        else
            flag_Z <= '0';
        end if;

        -- Ustawianie Flagi S (Znak)
        flag_S <= v_wynik(15);

        -- Ustawianie Flagi P (Parzystość)
        v_parity := '0';
        for i in 0 to 15 loop
            v_parity := v_parity xor v_wynik(i);
        end loop;
        flag_P <= not v_parity;

    end process;
end Behavioral;
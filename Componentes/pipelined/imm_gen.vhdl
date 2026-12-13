LIBRARY ieee;
USE ieee.std_logic_1164.all;

ENTITY imm_gen IS
	PORT(
		instruction : IN  STD_LOGIC_VECTOR(31 downto 0);
		imm_out     : OUT STD_LOGIC_VECTOR(31 downto 0)
	);
END imm_gen;

ARCHITECTURE behavioral OF imm_gen IS
	ALIAS opcode : STD_LOGIC_VECTOR(6 downto 0) IS instruction(6 downto 0);
	ALIAS sel : STD_LOGIC_VECTOR(1 downto 0) IS instruction(31 downto 30);
	ALIAS imm : STD_LOGIC_VECTOR(9 downto 0) IS instruction(29 downto 20);
	ALIAS funct3 : STD_LOGIC_VECTOR(2 downto 0) IS instruction(14 downto 12);
	ALIAS vecSizePC : STD_LOGIC_VECTOR(1 downto 0) IS instruction(31 downto 30);
BEGIN

	PROCESS(instruction, opcode)
	BEGIN
		CASE opcode IS
			-- Tipo-I (ex: Load, addi)
			WHEN "0000011" | "0010011" | "1100111" =>
				IF((funct3 = ("001") OR funct3 = ("101"))) THEN
					IF(sel = "00") THEN
						imm_out <= "00" & imm(7 downto 6) & "00" & imm(5 downto 4) & "00" & imm(3 downto 2) & "00" & imm(1 downto 0) & "00" & imm(7 downto 6) & "00" & imm(5 downto 4) & "00" & imm(3 downto 2) & "00" & imm(1 downto 0);
					ELSIF(sel = "01") THEN
						imm_out <= "000" & imm(9 downto 5) & "000" & imm(4 downto 0) & "000" & imm(9 downto 5) & "000" & imm(4 downto 0);
					ELSIF(sel = "10") THEN
						imm_out <= "00000000000" & imm(9 downto 5) & "00000000000" & imm(4 downto 0);
					ELSE
						imm_out <= (31 downto 10 => '0') & imm;
					END IF;
				ELSIF((funct3 = "000") AND (opcode = "0010011")) THEN
					IF(sel = "00") THEN
						imm_out <= imm(7 downto 4) & imm(3 downto 0) & imm(7 downto 4) & imm(3 downto 0) & imm(7 downto 4) & imm(3 downto 0) & imm(7 downto 4) & imm(3 downto 0);
					ELSIF(sel = "01") THEN
						imm_out <= imm(7 downto 0) & imm(7 downto 0) & imm(7 downto 0) & imm(7 downto 0);
					ELSIF(sel = "10") THEN
						imm_out <=  (31 downto 26 => imm(9)) & imm(9 downto 0) & (16 downto 11 => imm(9)) & imm(9 downto 0);
					ELSE
						imm_out <= (31 downto 10 => imm(9)) & imm;
					END IF;
				ELSE
					imm_out <= (31 downto 12 => instruction(31)) & instruction(31 downto 20);
				END IF;

			-- Tipo-S (ex: Store)
			WHEN "0100011" =>
				imm_out <= (31 downto 12 => instruction(31)) & instruction(31 downto 25) & instruction(11 downto 7);

			-- Tipo-B (ex: Branch / Desvios)
			WHEN "1100011" =>
				imm_out <= (31 downto 12 => instruction(31)) & instruction(7) & instruction(30 downto 25) & instruction(11 downto 8) & '0';
				
			-- Tipo-U
			WHEN "0110111"  =>
				imm_out <= instruction(31 downto 12) & x"000";
			WHEN "0010111" =>
				IF(VecSizePC = "11") THEN
					imm_out <= instruction(29 downto 12) & "00000000000000";
				ELSIF(VecSizePC = "10") THEN
					imm_out <= instruction(29 downto 21) & "0000000" & instruction(20 downto 12) & "0000000";
				ELSIF(VecSizePC = "01") THEN
					imm_out <= instruction(27 downto 24) & "0000" & instruction(23 downto 20) & "0000" & instruction(19 downto 16) & "0000" & instruction(15 downto 12) & "0000";
				ELSE
					imm_out <= instruction(27 downto 26) & "00" & instruction(25 downto 24) & "00" & instruction(23 downto 22) & "00" & instruction(21 downto 20) & "00"
					& instruction(19 downto 18) & "00" & instruction(17 downto 16) & "00" & instruction(15 downto 14) & "00" & instruction(13 downto 12) & "00";
				END IF;
			-- Tipo-J
			WHEN "1101111" =>
    				imm_out <= (31 downto 21 => instruction(31)) &  -- 11 bits de extensão de sinal
               			instruction(31)                  &  -- imm[20]       (1 bit)
               			instruction(19 downto 12)        &  -- imm[19:12]    (8 bits)
               			instruction(20)                  &  -- imm[11]       (1 bit)
               			instruction(30 downto 21)        &  -- imm[10:1]     (10 bits)
               		'0';
			WHEN OTHERS =>
				imm_out <= (others => '0');
		END CASE;
	END PROCESS;

END behavioral;
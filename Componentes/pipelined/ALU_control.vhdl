LIBRARY ieee;
USE ieee.std_logic_1164.all;

ENTITY ALU_control IS
	PORT(
		instruction : IN  STD_LOGIC_VECTOR(31 downto 0);
		ALUOp  : IN STD_LOGIC;
		selector : OUT STD_LOGIC_VECTOR(2 downto 0);
		mode : OUT STD_LOGIC_VECTOR(1 downto 0);
		Vec_Size : OUT STD_LOGIC_VECTOR(1 downto 0);
		IsVec : OUT STD_LOGIC;
		auipc : OUT STD_LOGIC
	);
END ALU_control;

ARCHITECTURE behavioral OF ALU_control IS
	SIGNAL opcode : STD_LOGIC_VECTOR(6 downto 0);
	SIGNAL funct3 : STD_LOGIC_VECTOR(14 downto 12);
	SIGNAL funct7 : STD_LOGIC_VECTOR(31 downto 25);
	SIGNAL funct7_nosel : STD_LOGIC_VECTOR(31 downto 27);
BEGIN

	opcode <= instruction(6 downto 0);
	funct3 <= instruction(14 downto 12);
	funct7 <= instruction(31 downto 25);
	funct7_nosel <= instruction(31 downto 27);

	PROCESS(ALUOp, opcode, funct3, funct7, funct7_nosel)
		BEGIN
			selector <= "000";
			IF(ALUOp = '0') THEN
				IF(opcode = "0010111") THEN
					IsVec <= '1';
					mode <= "00";
					auipc <= '1';
					selector <= "000";
					Vec_Size <= instruction(31 downto 30);
				ELSE
					Vec_Size <= "00";
					mode <= "00";
					selector <= "000";
					IsVec <= '0';
					auipc <= '0';
				END IF;
			ELSIF(opcode = "1100011") THEN
				Vec_Size <= "00";
				mode <= "00";
				selector <= "001";
				IsVec <= '0';
				auipc <= '0';
			ELSE
					IF(opcode = "0110011") THEN
						Vec_Size <= instruction(26 downto 25);
					ELSE
						Vec_Size <= instruction(31 downto 30);
					END IF;
					mode <= "00";
					IF((opcode = "0110011" AND funct7_nosel = "00000") OR opcode = "0010011") THEN
						IF(funct3 = "000") THEN
							IsVec <= '1';
							selector <= "000";
						ELSIF(funct3 = "111") THEN
							IsVec <= '0';
							selector <= "010";
						ELSIF(funct3 = "110") THEN
							IsVec <= '0';
							selector <= "011";
						ELSIF(funct3 = "100") THEN
							IsVec <= '0';
							selector <= "100";
						ELSIF(funct3 = "001") THEN
							IsVec <= '1';
							mode <= "10";
							selector <= "101";
						ELSIF(funct3 = "101") THEN
							IsVec <= '1';
							mode <= "11";
							selector <= "110";
						END IF;
						auipc <= '0';
					ELSIF(funct7_nosel = "01000") THEN
						IsVec <= '1';
						mode <= "01";
						selector <= "001";
						auipc <= '0';
					END IF;
			END IF;
		END PROCESS;
END behavioral;
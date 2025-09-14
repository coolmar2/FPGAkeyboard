ENTITY uart_tx IS
	PORT(rst, clk : IN BIT;
		send : IN BIT;
		data : IN BIT_VECTOR(7 downto 0);
		txd, cts : OUT BIT);
END uart_tx;
ARCHITECTURE behavioral OF uart_tx IS
	signal busy : BIT; -- used to ensure only one transmission when SEND goes high
	signal parity_bit : BIT;
	signal data_reg : BIT_VECTOR(10 downto 0);
	signal temp0	: bit_VECTOR(7 downto 0);
BEGIN
	temp0(0) <= data(0);
	gen: FOR i in 1 to 7 generate
		temp0(i) <= temp0(i-1) XOR data(i);
	end generate;
	parity_bit <= temp0(7);-- compute parity bit value
	
	process(clk, rst)
		variable bit_counter : integer range 0 to 10;
	begin
		if rst = '0' then
			busy <= '0';
			data_reg <= "00000000000";
			cts <= '1';
			TXD <= '1';
		elsif (clk'EVENT AND clk='1') then
			if(send='1' and busy='0')then
				data_reg <= '1' & parity_bit & DATA & '0'; -- load shift register
				busy <= '1';
				cts <= '0';
			end if;
			if busy = '1' then
				TXD <= data_reg(0); -- assign a value to transmission bit
				data_reg <= '1' & data_reg(10 downto 1); -- shift to the right
				if bit_counter = 10 then -- check if enough bit have been shifted out
					busy <= '0';
					TXD <= '1';
					cts <= '1';
					data_reg <= "00000000000";
				end if;
				bit_counter := bit_counter + 1;
			end if;
		end if;
end process;
END behavioral;

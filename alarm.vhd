library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alarm is 

Port (
	Reset : in std_logic; 
	SetAlarm    : in  std_logic;   -- active HIGH
    	SetHour    : in  std_logic;   -- active LOW
    	SetMinute  : in  std_logic;   -- active LOW
    	SetMSD     : in  std_logic_vector(3 downto 0);
    	SetLSD     : in  std_logic_vector(3 downto 0);
    	minutes : out unsigned(5 downto 0);
    	hours   : out unsigned(4 downto 0));
end alarm; 
	

architecture behav of alarm is
	signal alarm_temp_minute : unsigned(5 downto 0); 
	signal alarm_temp_hour : unsigned (4 downto 0); 
begin
	process(Reset, SetAlarm, SetHour, SetMinute, SetMSD, SetLSD)
	begin 
   		if reset = '0' then
			alarm_temp_minute <= (others => '0');
			alarm_temp_hour <= (others => '0');
		elsif SetAlarm = '1' then
			if SetHour = '0' then
					alarm_temp_hour <= to_unsigned(10 * to_integer(unsigned(SetMSD)) + to_integer(unsigned(SetLSD)), 5);
			elsif SetMinute = '0' then 
					alarm_temp_minute <= to_unsigned(10 * to_integer(unsigned(SetMSD)) + to_integer(unsigned(SetLSD)), 6);
			end if;
		end if; 
		
		
	
		
	end process; 
	minutes <= alarm_temp_minute; 
	hours <= alarm_temp_hour; 

end behav; 

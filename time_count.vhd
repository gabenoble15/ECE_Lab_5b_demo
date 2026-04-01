library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
entity time_counter is
Port (
    Clk        : in  std_logic;   
    Reset      : in  std_logic;   
    SetTime    : in  std_logic;   -- active HIGH
    SetHour    : in  std_logic;   -- active LOW
    SetMinute  : in  std_logic;   -- active LOW
    SetMSD     : in  std_logic_vector(3 downto 0);
    SetLSD     : in  std_logic_vector(3 downto 0);
    seconds : out unsigned(5 downto 0);
    minutes : out unsigned(5 downto 0);
    hours   : out unsigned(4 downto 0));
end time_counter;

architecture behav of time_counter is
	signal temp_second : unsigned(5 downto 0); 
	signal temp_minute : unsigned(5 downto 0); 
	signal temp_hour : unsigned (4 downto 0); 

begin
	process(Clk, Reset, SetTime, SetHour, SetMinute, SetMSD, SetLSD)
	begin 
   		if reset = '0' then
			temp_second <= (others => '0');
			temp_minute <= (others => '0');
			temp_hour <= (others => '0');
		elsif rising_edge(Clk) then
			if SetTime = '1' then
       				if SetHour = '0' then
					temp_hour <= to_unsigned(10 * to_integer(unsigned(SetMSD)) + to_integer(unsigned(SetLSD)), 5);
				elsif SetMinute = '0' then 
					temp_minute <= to_unsigned(10 * to_integer(unsigned(SetMSD)) + to_integer(unsigned(SetLSD)), 6);
				end if;
			else
				if temp_second = "111011" then			---else do normal counting
					temp_second <= (others => '0');
					if temp_minute = "111011" then
						temp_minute <= (others => '0');
						if temp_hour = "10111" then
							temp_hour <= (others => '0'); 
						else 
							temp_hour <= temp_hour + 1;
						end if; 
					else 
						temp_minute <= temp_minute + 1; 
	
					end if;
				else
					temp_second <= temp_second + 1;
				end if;
			end if; 
			
		end if; 
	end process; 
	seconds <= temp_second; 
	minutes <= temp_minute; 
	hours <= temp_hour; 
end behav; 
	
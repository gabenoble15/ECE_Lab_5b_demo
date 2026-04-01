library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity clock_divider is
    Port (
        clk     : in  std_logic;
        reset   : in  std_logic;
        clk_out : out std_logic
    );
end clock_divider;

architecture behav of clock_divider is
    signal counter : unsigned(25 downto 0);
    signal clk_div : std_logic;
begin
    process(clk, reset)
    begin
        if reset = '0' then
            counter <= (others => '0');
            clk_div <= '0';
        elsif rising_edge(clk) then
            if counter = 24_999_999 then
                counter <= (others => '0');
                clk_div <= not clk_div;
            else
                counter <= counter + 1;
            end if;
        end if;
    end process;
    clk_out <= clk_div;
end behav;

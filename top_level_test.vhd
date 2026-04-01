library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity clock24_test is
Port (
    Clk : in std_logic;
    Reset : in std_logic;
    SetTime : in std_logic;
    SetAlarm : in std_logic;
    Turn_Alarm_On_Off : in std_logic;
    SetMSD : in std_logic_vector(3 downto 0);
    SetLSD : in std_logic_vector(3 downto 0);
    SetHour : in std_logic;
    SetMinute : in std_logic;
    HMSD : out std_logic_vector(6 downto 0);
    HLSD : out std_logic_vector(6 downto 0);
    MMSD : out std_logic_vector(6 downto 0);
    MLSD : out std_logic_vector(6 downto 0);
    SMSD : out std_logic_vector(6 downto 0);
    SLSD : out std_logic_vector(6 downto 0);
    Alarm_On_Off_Indicator : out std_logic;
    Alarm_Light : out std_logic
);
end clock24_test;

architecture structural of clock24_test is

    component time_counter
    Port (
        Clk       : in  std_logic;
        Reset     : in  std_logic;
        SetTime   : in  std_logic;
        SetHour   : in  std_logic;
        SetMinute : in  std_logic;
        SetMSD    : in  std_logic_vector(3 downto 0);
        SetLSD    : in  std_logic_vector(3 downto 0);
        seconds   : out unsigned(5 downto 0);
        minutes   : out unsigned(5 downto 0);
        hours     : out unsigned(4 downto 0)
    );
    end component;

    component clock_divider
    Port (
        clk     : in  std_logic;
        reset   : in  std_logic;
        clk_out : out std_logic
    );
    end component;

    component alarm
    Port(
        Reset     : in std_logic;
        SetAlarm  : in std_logic;
        SetHour   : in std_logic;
        SetMinute : in std_logic;
        SetMSD    : in std_logic_vector(3 downto 0);
        SetLSD    : in std_logic_vector(3 downto 0);
        minutes   : out unsigned(5 downto 0);
        hours     : out unsigned(4 downto 0)
    );
    end component;

    component BCDconverter
    Port (
        Din : in std_logic_vector(7 downto 0);
        Do1 : out std_logic_vector(3 downto 0);
        Do2 : out std_logic_vector(3 downto 0)
    );
    end component;

    component display_circuit
    Port (
        BCD      : in std_logic_vector(3 downto 0);
        Segments : out std_logic_vector(6 downto 0)
    );
    end component;

    signal Clk_1hz : std_logic;
    signal temp_second : unsigned(5 downto 0);
    signal temp_minute : unsigned(5 downto 0);
    signal temp_hour   : unsigned(4 downto 0);

    signal alarm_temp_minute : unsigned(5 downto 0);
    signal alarm_temp_hour   : unsigned(4 downto 0);

    signal alarm_enable : std_logic := '0';
    signal alarm_match  : std_logic;
    signal flash_count  : unsigned(5 downto 0) := (others => '0');
    signal flash_state  : std_logic := '0';
    signal alarm_active : std_logic := '0';
    signal prev_turn_alarm : std_logic := '0';

    signal sec_bin  : std_logic_vector(7 downto 0);
    signal min_bin  : std_logic_vector(7 downto 0);
    signal hour_bin : std_logic_vector(7 downto 0);

    signal sec_bcd_lsd  : std_logic_vector(3 downto 0);
    signal sec_bcd_msd  : std_logic_vector(3 downto 0);
    signal min_bcd_lsd  : std_logic_vector(3 downto 0);
    signal min_bcd_msd  : std_logic_vector(3 downto 0);
    signal hour_bcd_lsd : std_logic_vector(3 downto 0);
    signal hour_bcd_msd : std_logic_vector(3 downto 0);

begin

    alarm_match <= '1' when (temp_hour = alarm_temp_hour and temp_minute = alarm_temp_minute) else '0';

    sec_bin  <= "00"  & std_logic_vector(temp_second);
    min_bin  <= "00"  & std_logic_vector(temp_minute);
    hour_bin <= "000" & std_logic_vector(temp_hour);

    convertClk : clock_divider
        port map (
            clk     => Clk,
            reset   => Reset,
            clk_out => Clk_1hz
        );

    getTime : time_counter
        port map (
            Clk       => Clk_1hz,
            Reset     => Reset,
            SetTime   => SetTime,
            SetHour   => SetHour,
            SetMinute => SetMinute,
            SetMSD    => SetMSD,
            SetLSD    => SetLSD,
            seconds   => temp_second,
            minutes   => temp_minute,
            hours     => temp_hour
        );

    AlarmTime : alarm
        port map (
            Reset     => Reset,
            SetAlarm  => SetAlarm,
            SetHour   => SetHour,
            SetMinute => SetMinute,
            SetMSD    => SetMSD,
            SetLSD    => SetLSD,
            minutes   => alarm_temp_minute,
            hours     => alarm_temp_hour
        );

    secBCD : BCDconverter
        port map (
            Din => sec_bin,
            Do1 => sec_bcd_lsd,
            Do2 => sec_bcd_msd
        );

    minBCD : BCDconverter
        port map (
            Din => min_bin,
            Do1 => min_bcd_lsd,
            Do2 => min_bcd_msd
        );

    hourBCD : BCDconverter
        port map (
            Din => hour_bin,
            Do1 => hour_bcd_lsd,
            Do2 => hour_bcd_msd
        );

    secLSD_display : display_circuit
        port map (
            BCD      => sec_bcd_lsd,
            Segments => SLSD
        );

    secMSD_display : display_circuit
        port map (
            BCD      => sec_bcd_msd,
            Segments => SMSD
        );

    minLSD_display : display_circuit
        port map (
            BCD      => min_bcd_lsd,
            Segments => MLSD
        );

    minMSD_display : display_circuit
        port map (
            BCD      => min_bcd_msd,
            Segments => MMSD
        );

    hourLSD_display : display_circuit
        port map (
            BCD      => hour_bcd_lsd,
            Segments => HLSD
        );

    hourMSD_display : display_circuit
        port map (
            BCD      => hour_bcd_msd,
            Segments => HMSD
        );

    process(Clk_1hz, Reset)
    begin
        if Reset = '0' then
            alarm_enable    <= '0';
            alarm_active    <= '0';
            flash_count     <= (others => '0');
            flash_state     <= '0';
            prev_turn_alarm <= '0';

        elsif rising_edge(Clk_1hz) then
            if Turn_Alarm_On_Off = '1' and prev_turn_alarm = '0' then
                alarm_enable <= not alarm_enable;
            end if;

            prev_turn_alarm <= Turn_Alarm_On_Off;

            if alarm_match = '1' and alarm_enable = '1' and alarm_active = '0' then
                alarm_active <= '1';
                flash_count  <= (others => '0');
                flash_state  <= '1';

            elsif alarm_active = '1' then
                if flash_count < 29 then
                    flash_count <= flash_count + 1;
                    flash_state <= not flash_state;
                else
                    alarm_active <= '0';
                    flash_state  <= '0';
                end if;

            else
                flash_state <= '0';
            end if;
        end if;
    end process;

    Alarm_Light <= flash_state;
    Alarm_On_Off_Indicator <= alarm_enable;

end structural;

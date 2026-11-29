library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_sinewave is
end entity;

architecture sim of tb_sinewave is

    component sineWave_core is
        port (
            clk         : in  std_logic;
            reset       : in  std_logic;
            period      : in  unsigned(31 downto 0);
            sine_result : out std_logic_vector(7 downto 0)
        );
    end component;

    signal clk_tb    : std_logic := '0';
    signal reset_tb  : std_logic := '0';
    signal period_tb : unsigned(31 downto 0) := to_unsigned(5000, 32); 
    signal sine_tb   : std_logic_vector(7 downto 0);

begin

    dut : sineWave_core
        port map (
            clk         => clk_tb,
            reset       => reset_tb,
            period      => period_tb,
            sine_result => sine_tb
        );

    
    clk_gen : process
    begin
        clk_tb <= '0';
        wait for 10 ns;
        clk_tb <= '1';
        wait for 10 ns;
    end process;

    
    stim : process
    begin
        
        reset_tb  <= '0';
        period_tb <= to_unsigned(5000, 32); 
        wait for 60 ns;

        
        reset_tb  <= '1';
        wait for 150 us;

        
        period_tb <= to_unsigned(50000, 32);
        wait for 250 us;

        wait;
    end process;

end architecture;

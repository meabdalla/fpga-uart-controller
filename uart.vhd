library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity uart is
    generic (
        CLK_FREQ  : integer := 100000000; -- 100 MHz
        BAUD_RATE : integer := 115200
    );
    port (
        clk       : in  std_logic;
        reset     : in  std_logic;
        
        -- Transmit Interface
        tx_start  : in  std_logic;
        tx_data   : in  std_logic_vector(7 downto 0);
        tx_busy   : out std_logic;
        tx_line   : out std_logic;
        
        -- Receive Interface
        rx_line   : in  std_logic;
        rx_data   : out std_logic_vector(7 downto 0);
        rx_ready  : out std_logic
    );
end uart;

architecture Behavioral of uart is
    constant BIT_PERIOD : integer := CLK_FREQ / BAUD_RATE;
    
    -- TX Signals
    type tx_state_type is (IDLE, START, DATA, STOP);
    signal tx_state : tx_state_type := IDLE;
    signal tx_timer : integer range 0 to BIT_PERIOD := 0;
    signal tx_bit_idx : integer range 0 to 7 := 0;
    signal tx_shifter : std_logic_vector(7 downto 0) := (others => '0');
    
    -- RX Signals
    type rx_state_type is (IDLE, START, DATA, STOP);
    signal rx_state : rx_state_type := IDLE;
    signal rx_timer : integer range 0 to BIT_PERIOD := 0;
    signal rx_bit_idx : integer range 0 to 7 := 0;
    signal rx_shifter : std_logic_vector(7 downto 0) := (others => '0');
    
begin

    -- ==========================================
    -- UART TRANSMITTER
    -- ==========================================
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                tx_state <= IDLE;
                tx_line <= '1';
                tx_busy <= '0';
                tx_timer <= 0;
            else
                case tx_state is
                    when IDLE =>
                        tx_line <= '1';
                        tx_busy <= '0';
                        if tx_start = '1' then
                            tx_state <= START;
                            tx_shifter <= tx_data;
                            tx_busy <= '1';
                            tx_timer <= 0;
                        end if;
                        
                    when START =>
                        tx_line <= '0'; -- Start Bit
                        if tx_timer < BIT_PERIOD - 1 then
                            tx_timer <= tx_timer + 1;
                        else
                            tx_timer <= 0;
                            tx_state <= DATA;
                            tx_bit_idx <= 0;
                        end if;
                        
                    when DATA =>
                        tx_line <= tx_shifter(tx_bit_idx);
                        if tx_timer < BIT_PERIOD - 1 then
                            tx_timer <= tx_timer + 1;
                        else
                            tx_timer <= 0;
                            if tx_bit_idx < 7 then
                                tx_bit_idx <= tx_bit_idx + 1;
                            else
                                tx_state <= STOP;
                            end if;
                        end if;
                        
                    when STOP =>
                        tx_line <= '1'; -- Stop Bit
                        if tx_timer < BIT_PERIOD - 1 then
                            tx_timer <= tx_timer + 1;
                        else
                            tx_state <= IDLE;
                        end if;
                end case;
            end if;
        end if;
    end process;

    -- ==========================================
    -- UART RECEIVER
    -- ==========================================
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                rx_state <= IDLE;
                rx_ready <= '0';
                rx_timer <= 0;
            else
                case rx_state is
                    when IDLE =>
                        rx_ready <= '0';
                        rx_timer <= 0;
                        if rx_line = '0' then -- Start Bit Detected
                            rx_state <= START;
                        end if;
                        
                    when START =>
                        if rx_timer < (BIT_PERIOD / 2) - 1 then -- Sample middle of start bit
                            rx_timer <= rx_timer + 1;
                        else
                            if rx_line = '0' then
                                rx_timer <= 0;
                                rx_state <= DATA;
                                rx_bit_idx <= 0;
                            else
                                rx_state <= IDLE; -- False start
                            end if;
                        end if;
                        
                    when DATA =>
                        if rx_timer < BIT_PERIOD - 1 then
                            rx_timer <= rx_timer + 1;
                        else
                            rx_timer <= 0;
                            rx_shifter(rx_bit_idx) <= rx_line;
                            if rx_bit_idx < 7 then
                                rx_bit_idx <= rx_bit_idx + 1;
                            else
                                rx_state <= STOP;
                            end if;
                        end if;
                        
                    when STOP =>
                        if rx_timer < BIT_PERIOD - 1 then
                            rx_timer <= rx_timer + 1;
                        else
                            rx_state <= IDLE;
                            rx_data <= rx_shifter;
                            rx_ready <= '1';
                        end if;
                end case;
            end if;
        end if;
    end process;

end Behavioral;

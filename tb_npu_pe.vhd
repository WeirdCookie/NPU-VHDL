# This is a testbench for the NPU processing element (PE) module.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_npu_pe is
end entity tb_npu_pe;

architecture behavior of tb_npu_pe is
    constant C_CLK_PERIOD : time := 10 ns;

    signal clk         : std_logic := '0';
    signal rst         : std_logic := '1';
    signal clear_acc   : std_logic := '0';
    signal en          : std_logic := '0';
    signal apply_relu  : std_logic := '0';
    signal activation  : signed(7 downto 0) := (others => '0');
    signal weight      : signed(7 downto 0) := (others => '0');
    signal result_out  : signed(31 downto 0);
    signal state       : integer := 0;

    component npu_pe is
        port (
            clk         : in  std_logic;
            rst         : in  std_logic;
            clear_acc   : in  std_logic;
            en          : in  std_logic;
            apply_relu  : in  std_logic;
            activation  : in  signed(7 downto 0);
            weight      : in  signed(7 downto 0);
            result_out  : out signed(31 downto 0)
        );
    end component;
begin
    clk <= not clk after C_CLK_PERIOD / 2;

    dut : npu_pe
        port map (
            clk         => clk,
            rst         => rst,
            clear_acc   => clear_acc,
            en          => en,
            apply_relu  => apply_relu,
            activation  => activation,
            weight      => weight,
            result_out  => result_out
        );

    stim_proc : process(clk)
    begin
        if rising_edge(clk) then
            case state is
                when 0 =>
                    rst <= '0';
                    state <= 1;

                when 1 =>
                    clear_acc <= '1';
                    state <= 2;

                when 2 =>
                    clear_acc <= '0';
                    en <= '1';
                    activation <= to_signed(2, 8);
                    weight <= to_signed(3, 8);
                    state <= 3;

                when 3 =>
                    activation <= to_signed(5, 8);
                    weight <= to_signed(4, 8);
                    state <= 4;

                when 4 =>
                    activation <= to_signed(10, 8);
                    weight <= to_signed(7, 8);
                    state <= 5;

                when 5 =>
                    en <= '0';
                    activation <= (others => '0');
                    weight <= (others => '0');
                    state <= 6;

                when 6 =>
                    assert result_out = to_signed(96, 32)
                        report "Unexpected accumulated result: " & integer'image(to_integer(result_out))
                        severity error;
                    clear_acc <= '1';
                    state <= 7;

                when 7 =>
                    clear_acc <= '0';
                    en <= '1';
                    apply_relu <= '1';
                    activation <= to_signed(-2, 8);
                    weight <= to_signed(3, 8);
                    state <= 8;

                when 8 =>
                    en <= '0';
                    assert result_out = (result_out'range => '0')
                        report "ReLU did not clamp negative accumulator"
                        severity error;
                    report "NPU PE testbench finished" severity note;
                    state <= 9;

                when others =>
                    null;
            end case;
        end if;
    end process;

end architecture behavior;

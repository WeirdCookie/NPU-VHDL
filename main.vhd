library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity npu_pe is
    port (
        clk : in std_logic;
        rst : in std_logic;
        clear_acc : in std_logic;
        en : in std_logic;
        apply_relu: in std_logic;
        activation : in signed(7 downto 0);
        weight : in signed(7 downto 0);
        result_out : out signed(31 downto 0)
        
    );

end entity npu_pe;

architecture rtl of npu_pe is 
    signal accumulator : signed(31 downto 0) := (others => '0');
    signal product : signed(15 downto 0);
begin
    product <= activation * weight;

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                accumulator <= (others => '0');
            elsif clear_acc = '1' then
                accumulator <= (others => '0');
            elsif en = '1' then
                accumulator <= accumulator + resize(product, 32);
            end if;
        end if;
    end process;
    result_out <= (others => '0') when apply_relu = '1' and accumulator < 0 else accumulator;

end architecture rtl;

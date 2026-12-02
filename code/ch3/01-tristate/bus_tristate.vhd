-- Two tri-state buffers driving the same signal BUSS.
-- BUSS has TWO drivers, so its type must be RESOLVED (std_logic, not std_ulogic).
library ieee;
use ieee.std_logic_1164.all;

entity bus_tristate is
  port (ENB1, ENB2 : in  std_logic;
        D1, D2     : in  std_logic;
        BUSS       : out std_logic);
end entity;

architecture arch of bus_tristate is
begin
  TRISTATE1 : process (ENB1, D1)
  begin
    if ENB1 = '1' then
      BUSS <= D1;
    else
      BUSS <= 'Z';            -- high impedance: "disconnected"
    end if;
  end process;

  TRISTATE2 : process (ENB2, D2)
  begin
    if ENB2 = '1' then
      BUSS <= D2;
    else
      BUSS <= 'Z';
    end if;
  end process;
end architecture;

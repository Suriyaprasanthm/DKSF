// -----------------------------------------------------------------------------
// A3 Build Challenge: village water-tank level indicator.
// Author: Suriya Prasanth M
//   level 0-2 EMPTY, 3-6 LOW, 7-11 HALF, 12-15 FULL
//   led: EMPTY 0001, LOW 0011, HALF 0111, FULL 1111
//   pump_on = 1 only when the tank is EMPTY and the sensor is OK
//   sensor_ok = 0: fault = 1, pump_on = 0, led = 1010, state = EMPTY
// -----------------------------------------------------------------------------
module tank_level
  import tank_pkg::*;
(
  input  logic [3:0]  level,
  input  logic        sensor_ok,
  output tank_state_e state,
  output logic [3:0]  led,
  output logic        pump_on,
  output logic        fault
);
  always_comb begin
    // Fail-safe defaults: never run the pump when the sensor is faulty.
    state   = EMPTY;
    led     = 4'b1010;
    pump_on = 1'b0;
    fault   = 1'b1;

    if (sensor_ok) begin
      fault = 1'b0;
      if (level <= 4'd2) begin
        state   = EMPTY;
        led     = 4'b0001;
        pump_on = 1'b1;
      end else if (level <= 4'd6) begin
        state   = LOW;
        led     = 4'b0011;
        pump_on = 1'b0;
      end else if (level <= 4'd11) begin
        state   = HALF;
        led     = 4'b0111;
        pump_on = 1'b0;
      end else begin
        state   = FULL;
        led     = 4'b1111;
        pump_on = 1'b0;
      end
    end
  end
endmodule

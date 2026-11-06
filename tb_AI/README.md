# Counter 16-bit DV — khop voi RTL da gui

Day la bo testbench SystemVerilog da bo `overflow_mode` va khop voi RTL `counter.sv` trong thu muc nay.

## Dac ta RTL
- `counter` reset bat dong bo muc thap, dem tang 1 o canh len khi enable=1; giu gia tri khi enable=0.
- `overflow` la tin hieu to hop: `enable && (counter == 16'hFFFF)`.
- Tai FFFF va enable=1: overflow=1. Tai FFFF va enable=0: overflow=0.
- Khi dem tu FFFF ve 0000: overflow tro ve 0 (sau cap nhat counter).

## Compile va chay tren Questa/ModelSim (tu thu muc chua cac file)
```sh
vlog -sv interface.sv transaction.sv generator.sv driver.sv monitor.sv scoreboard.sv environment.sv test.sv counter.sv testbench.sv
vsim -c tb -do "run -all; quit -f"
```

## Thu tu doc
1. `counter.sv` la DUT cua ban, duoc copy nguyen van.
2. `transaction.sv`, `interface.sv` xac dinh du lieu va tin hieu.
3. `generator.sv`: reset -> count -> hold -> reset -> den FFFF -> HOLD TAI FFFF -> wrap -> random.
4. `driver.sv`: drive tai negedge va cho N canh len.
5. `monitor.sv`: lay mau sau canh len 1 ps.
6. `scoreboard.sv`: expected_counter va expected_overflow theo bieu thuc RTL, so sanh ca hai.
7. `environment.sv`, `test.sv`, `testbench.sv`: ket noi, dieu khien va ket thuc.

Chua chay simulator HDL trong moi truong tao file; ket qua PASS/FAIL phai duoc xac nhan bang simulation tren may ban. Watchdog 1ms chi bao ve test bi treo, khong quyet dinh PASS.

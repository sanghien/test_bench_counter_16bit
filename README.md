# Counter 16-bit — SystemVerilog Testbench

Project thực hành thiết kế và kiểm chứng bộ đếm tăng 16 bit bằng Verilog, SystemVerilog và UVM. Testbench tạo tín hiệu đầu vào, quan sát đầu ra và so sánh kết quả với mô hình tham chiếu trong scoreboard.

## Chức năng RTL

Module DUT: `counter_16_bit`.

| Tín hiệu | Hướng | Độ rộng | Chức năng |
| --- | --- | --- | --- |
| `clk` | Input | 1 bit | Clock; bộ đếm cập nhật tại cạnh lên |
| `rst_n` | Input | 1 bit | Reset bất đồng bộ, tích cực mức thấp |
| `enable` | Input | 1 bit | Cho phép đếm khi bằng `1` |
| `counter` | Output | 16 bit | Giá trị đếm từ `16'h0000` đến `16'hFFFF` |
| `overflow` | Output | 1 bit | Bằng `1` khi `enable = 1` và `counter = 16'hFFFF` |

- Khi `rst_n = 0`, `counter` trở về `0`, ưu tiên hơn `enable`.
- Khi `rst_n = 1` và `enable = 1`, mỗi cạnh lên clock tăng bộ đếm thêm `1`.
- Khi `enable = 0`, bộ đếm giữ nguyên giá trị.
- Khi đang ở `16'hFFFF` và tiếp tục đếm, bộ đếm quay về `16'h0000`.

`overflow` là tín hiệu tổ hợp theo biểu thức:

```systemverilog
overflow = enable && (counter == 16'hFFFF);
```

Vì vậy, khi giữ bộ đếm tại `FFFF` nhưng tắt `enable`, `overflow` bằng `0`. Sau khi bộ đếm quay về `0000`, `overflow` cũng bằng `0`.

## Cấu trúc thư mục

```text
counter_16bit/
├── rtl/
│   ├── counter.v          # RTL phiên bản Verilog
│   └── counter.sv         # RTL phiên bản SystemVerilog
├── tb/                    # Testbench và các bài thực hành SystemVerilog
├── tb_AI/                 # Testbench theo lớp, có scoreboard và báo cáo
├── uvm/                   # Môi trường kiểm chứng UVM
├── sim/
│   └── filelist.f         # Danh sách source dành cho môi trường UVM
├── Slides/                # Tài liệu của project
├── config.mk              # Các biến cấu hình mô phỏng
├── .gitignore             # Bỏ qua file sinh ra từ mô phỏng
└── README.md
```

Hai file `rtl/counter.v` và `rtl/counter.sv` cùng khai báo module `counter_16_bit`; chỉ biên dịch một phiên bản trong mỗi lần chạy. Các môi trường `tb/`, `tb_AI/` và `uvm/` cũng cần biên dịch riêng vì có tên interface, module hoặc class trùng nhau.

## Kiến trúc testbench trong `tb_AI/`

```text
Generator → mailbox → Driver → Interface → DUT
                                   ↓
                                Monitor → mailbox → Scoreboard
```

| File | Vai trò |
| --- | --- |
| `interface.sv` | Gom các tín hiệu kết nối DUT với testbench |
| `transaction.sv` | Định nghĩa dữ liệu của mỗi giao dịch |
| `generator.sv` | Tạo các tình huống reset, count, hold, overflow và random |
| `driver.sv` | Đưa tín hiệu đầu vào ra interface tại cạnh xuống clock |
| `monitor.sv` | Lấy mẫu sau cạnh lên clock `1 ps` để quan sát giá trị đã cập nhật |
| `scoreboard.sv` | Tính kết quả mong đợi, đối chiếu và thống kê lỗi |
| `environment.sv` | Kết nối và điều phối các thành phần |
| `test.sv` | Khởi tạo và chạy môi trường kiểm chứng |
| `testbench.sv` | Module top `tb`, tạo clock chu kỳ `10 ns` và kết nối DUT |

Các tình huống được tạo gồm reset ban đầu, đếm bình thường, giữ giá trị, đếm tiếp, reset khi đang bật `enable`, đếm đến `FFFF`, giữ tại `FFFF`, quay về `0000` và thay đổi ngẫu nhiên đầu vào.

## Chạy `tb_AI` bằng QuestaSim / ModelSim

Cần simulator hỗ trợ SystemVerilog class, mailbox và virtual interface. Các lệnh `vlib`, `vlog`, `vsim` phải có trong `PATH`, cùng license phù hợp.

### 1. Chuyển vào thư mục testbench

Chạy từ thư mục gốc project:

```bash
cd tb_AI
```

`cd` thay đổi thư mục làm việc; `tb_AI` là thư mục chứa testbench cần chạy. Các đường dẫn trong những lệnh tiếp theo được tính từ thư mục này.

### 2. Tạo thư viện mô phỏng

```bash
vlib work
```

`vlib` tạo thư viện để lưu kết quả biên dịch; `work` là tên thư viện. Nếu thư viện này đã tồn tại, có thể bỏ qua bước tạo.

### 3. Biên dịch RTL và testbench

```bash
vlog -sv -mfcu -work work \
  ../rtl/counter.sv \
  interface.sv transaction.sv generator.sv driver.sv \
  monitor.sv scoreboard.sv environment.sv test.sv testbench.sv
```

- `vlog`: trình biên dịch Verilog/SystemVerilog.
- `-sv`: bật chế độ SystemVerilog.
- `-mfcu`: biên dịch các file trong cùng một compilation unit để các class nhìn thấy khai báo của nhau.
- `-work work`: lưu kết quả biên dịch vào thư viện `work`.
- `../rtl/counter.sv`: file RTL; `..` nghĩa là thư mục cha.
- Các file tiếp theo là source testbench, được xếp theo thứ tự phụ thuộc khai báo.
- Dấu `\` ở cuối dòng nối lệnh sang dòng tiếp theo trong Bash.

### 4. Chạy mô phỏng

```bash
vsim -c work.tb -do "run -all; quit -f"
```

- `vsim`: khởi chạy simulator.
- `-c`: chạy ở chế độ dòng lệnh.
- `work.tb`: chọn module top `tb` trong thư viện `work`.
- `-do`: thực hiện chuỗi lệnh mô phỏng trong dấu ngoặc kép.
- `run -all`: chạy đến khi testbench kết thúc hoặc gặp lỗi dừng mô phỏng.
- `quit -f`: thoát simulator mà không hỏi xác nhận.

### Đọc kết quả

Scoreboard in số mẫu đã kiểm tra, số lần reset/hold, số lần quay vòng và số lỗi. Khi đạt các điều kiện trong scoreboard, báo cáo có dòng:

```text
RESULT: PASS (counter + combinational overflow)
```

Nếu xuất hiện `RESULT: FAIL / INCOMPLETE`, cần xem thống kê và thông báo lỗi phía trên. Testbench có watchdog `1 ms` để phát hiện trường hợp chạy quá thời gian dự kiến. Không nên chỉ dựa vào mã thoát của simulator để kết luận PASS; cần đọc báo cáo scoreboard.

## Môi trường UVM

Thư mục `uvm/` có sequence item, sequences, sequencer, driver, monitor, agent, scoreboard, coverage, environment và các test:

| Test | Các tình huống được tạo |
| --- | --- |
| `counter_basic_test` | Reset, đếm, giữ giá trị, đổi enable và reset giữa lúc đếm |
| `counter_boundary_test` | Giá trị biên, quay vòng và overflow |
| `counter_random_test` | Reset rồi tạo các giao dịch ngẫu nhiên |

Module top là `tb_top`. File `sim/filelist.f` sử dụng đường dẫn tương đối từ thư mục `sim/`. Khi chạy môi trường này, cần cấu hình thư viện UVM theo bản simulator đang dùng; chọn test bằng tham số `+UVM_TESTNAME=<tên_test>`.

`config.mk` hiện lưu các biến cấu hình, gồm test mặc định `counter_basic_test`; project chưa có Makefile để tự động thực thi các biến này.

## File bỏ qua trong Git

`.gitignore` loại bỏ thư viện mô phỏng `work/`, transcript, waveform và các file tạm/log. Mã nguồn, cấu hình và tài liệu vẫn được quản lý bằng Git.

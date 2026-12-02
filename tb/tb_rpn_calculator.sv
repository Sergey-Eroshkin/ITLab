`timescale 1ns/1ps

module tb_rpn_calculator();

    // Используем reg и wire для максимальной совместимости
    reg        clk;
    reg        rst_n;
    reg        start;
    wire [4:0] led;
    wire [6:0] hex3, hex2, hex1, hex0;
    
    integer error_count;

    // Экземпляр DUT с ускоренным тиком
    top_calculator #(
        .TICK_DIV(10) 
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .led(led),
        .hex3(hex3), 
        .hex2(hex2), 
        .hex1(hex1), 
        .hex0(hex0)
    );

    // Генератор тактового сигнала 50 МГц
    initial clk = 0;
    always #10 clk = ~clk;

    // --- Задачи (в классическом стиле Verilog) ---
    task load_mem;
        input [7:0] addr;
        input [7:0] data;
        begin
            force dut.main.mem.mem[addr] = data;
        end
    endtask

    task clear_mem;
        begin
            release dut.main.mem.mem;
        end
    endtask

    task run_calc;
        integer timeout;
        begin
            // Сброс
            rst_n = 0;
            start = 0;
            #100;
            rst_n = 1;
            #100;

            // Импульс старта (1 такт)
            @(posedge clk);
            start = 1;
            @(posedge clk);
            start = 0;

            // Ожидание завершения с таймаутом
            timeout = 0;
            while ((led[3] !== 1'b1 && led[4] !== 1'b1) && timeout < 5000) begin
                @(posedge clk);
                timeout = timeout + 1;
            end

            if (timeout >= 5000) begin
                $display("TIMEOUT: FSM did not finish!");
                $stop;
            end
            #200; // Ждем обновления индикаторов
        end
    endtask

    // --- Основной сценарий тестирования ---
    initial begin
        error_count = 0;
        rst_n = 0;
        start = 0;
        clear_mem();

        #200;
        $display("\n=== START RPN CALCULATOR TESTS ===");

        // ---------------------------------------------------------
        // Тест 1: 5 3 + (Ожидаем: 8, LEDR[3]=1)
        // ---------------------------------------------------------
        $display("\n--- Test 1: 5 3 + ---");
        load_mem(0, 8'h05);
        load_mem(1, 8'h03);
        load_mem(2, 8'h81);
        load_mem(3, 8'hFF);
        run_calc();
        
        if (dut.main.hex_number == 8'd8 && led[3] == 1'b1 && led[4] == 1'b0)
            $display("SUCCESS: Result = %0d", dut.main.hex_number);
        else begin
            $display("FAIL: Expected 8, got %0d (led3=%b, led4=%b)", dut.main.hex_number, led[3], led[4]);
            error_count = error_count + 1;
        end

        // ---------------------------------------------------------
        // Тест 2: 12 4 / 2 * (Ожидаем: 6, LEDR[3]=1)
        // ---------------------------------------------------------
        $display("\n--- Test 2: 12 4 / 2 * ---");
        clear_mem();
        load_mem(0, 8'h0C);
        load_mem(1, 8'h04);
        load_mem(2, 8'h84);
        load_mem(3, 8'h02);
        load_mem(4, 8'h83);
        load_mem(5, 8'hFF);
        run_calc();
        
        if (dut.main.hex_number == 8'd6 && led[3] == 1'b1 && led[4] == 1'b0)
            $display("SUCCESS: Result = %0d", dut.main.hex_number);
        else begin
            $display("FAIL: Expected 6, got %0d (led3=%b, led4=%b)", dut.main.hex_number, led[3], led[4]);
            error_count = error_count + 1;
        end

        // ---------------------------------------------------------
        // Тест 3: 5 + (Ожидаем: Ошибка, LEDR[4]=1)
        // ---------------------------------------------------------
        $display("\n--- Test 3: 5 + (Error: not enough operands) ---");
        clear_mem();
        load_mem(0, 8'h05);
        load_mem(1, 8'h81);
        load_mem(2, 8'hFF);
        run_calc();
        
        if (led[4] == 1'b1 && dut.main.hex_number == 8'hEE)
            $display("SUCCESS: Error caught");
        else begin
            $display("FAIL: Expected Error, got hex=%0h (led3=%b, led4=%b)", dut.main.hex_number, led[3], led[4]);
            error_count = error_count + 1;
        end

        // ---------------------------------------------------------
        // Тест 4: 10 0 / (Ожидаем: Ошибка деления на ноль)
        // ---------------------------------------------------------
        $display("\n--- Test 4: 10 0 / (Error: div by zero) ---");
        clear_mem();
        load_mem(0, 8'h0A);
        load_mem(1, 8'h00);
        load_mem(2, 8'h84);
        load_mem(3, 8'hFF);
        run_calc();
        
        if (led[4] == 1'b1 && dut.main.hex_number == 8'hEE)
            $display("SUCCESS: Error caught");
        else begin
            $display("FAIL: Expected Error, got hex=%0h (led3=%b, led4=%b)", dut.main.hex_number, led[3], led[4]);
            error_count = error_count + 1;
        end

        // ---------------------------------------------------------
        // Тест 5: 5 3 4 + (Ожидаем: Ошибка, лишние элементы)
        // ---------------------------------------------------------
        $display("\n--- Test 5: 5 3 4 + (Error: extra elements) ---");
        clear_mem();
        load_mem(0, 8'h05);
        load_mem(1, 8'h03);
        load_mem(2, 8'h04);
        load_mem(3, 8'h81);
        load_mem(4, 8'hFF);
        run_calc();
        
        if (led[4] == 1'b1 && dut.main.hex_number == 8'hEE)
            $display("SUCCESS: Error caught");
        else begin
            $display("FAIL: Expected Error, got hex=%0h (led3=%b, led4=%b)", dut.main.hex_number, led[3], led[4]);
            error_count = error_count + 1;
        end

        // ---------------------------------------------------------
        // Итог
        // ---------------------------------------------------------
        $display("\n=== TESTS COMPLETED ===");
        if (error_count == 0) 
            $display("ALL TESTS PASSED");
        else 
            $display("ERRORS FOUND: %0d", error_count);
            
        $stop;
    end

endmodule
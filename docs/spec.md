**# Specification**



**## Serial format**

**115200 baud, 8 data bits, no parity, 1 stop bit, LSB first, 16x RX oversampling.**



**## Clock and FIFOs**

**Single 50 MHz clock. TX and RX FIFOs: 8 bits wide, 16 deep.**

**Baud tick = clock / (16 x BAUDDIV).**



**## Registers (32-bit)**

**| Offset | Name    | Access | Bits |**

**|--------|---------|--------|------|**

**| 0x00   | TXDATA  | W      | \[7:0] byte; dropped if TX FIFO is full |**

**| 0x04   | RXDATA  | R      | \[7:0] byte; reads 0 if empty; reading pops |**

**| 0x08   | STATUS  | R/W1C  | 0 TX full, 1 TX empty, 2 RX full, 3 RX empty, 4 overrun, 5 framing error, 6 TX drop |**

**| 0x0C   | CTRL    | R/W    | 0 enable, 1 loopback, 2 RX interrupt, 3 TX interrupt |**

**| 0x10   | BAUDDIV | R/W    | \[15:0], reset value 27 |**



**STATUS bits 4-6 are sticky and cleared by writing 1.**



**## Behaviour**

**- RX overrun: the new byte is discarded.**

**- Framing error: the byte is discarded.**

**- RX interrupt: high while RX FIFO is not empty.**

**- TX interrupt: high while TX FIFO is empty.**

**- Reset: FIFOs empty, CTRL = 0.**


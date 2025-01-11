import sys
import random

template = sys.argv[1]
output_file = sys.argv[2]

output = open(output_file, 'w')


next_expected = 0


N = 256
THRESHOLD = 0.05

SUM_THRESHOLD = THRESHOLD * N * 2**15

x = []
frame_start = []
expected = [0] # The output is delayed by one clock cycle
a_rst_n = []

def signals():
    output.write("""
  STIMULI: process (clk, a_rst_n)
    variable count: integer := 0;
  begin
    if a_rst_n_tb = '0' then
      count := 0; 
      x <= (others => '0');
      frame_start <= '0';                 
    elsif rising_edge(clk) then
      case count is
""")
    for i in range (len(x)):
        output.write(f"        when {i} =>\n")
# write x in 2's complement on 16 bits
        output.write(f"          x <= std_logic_vector(to_signed({x[i]}, 16));\n")
        output.write(f"          frame_start <= '{'1' if frame_start[i] else '0'}';\n")
        output.write(f"          expected_output <= '{expected[i]}';\n")
        output.write(f"          a_rst_n <= '{a_rst_n[i]}';\n")
    output.write("""
        when others =>
          running <= '0';
""")
    output.write("     end case;\n")
    output.write("     count := count + 1;\n")
    output.write("    end if;\n")
    output.write("  end process;\n")

with open(template, 'r') as f:
    for line in f.readlines():
        output.write(line)
        if '-- GENERATE random' in line:
            sum_x = 0
            for i in range(256):
                r = random.randint(-2**15, 2**15 - 1)
                x.append(r)
                frame_start.append(int(i == 0))
                expected.append(next_expected)
                a_rst_n.append(1)
                sum_x += r**2
            if sum_x >= SUM_THRESHOLD:
                next_expected = 1
            else:
                next_expected = 0
        if '-- GENERATE under val' in line:
            for i in range(256):
                x.append(random.randint(- 2**5, 2**5))
                frame_start.append(int(i == 0))
                expected.append(next_expected)
                a_rst_n.append(1)
            next_expected = 0
        if '-- GENERATE over val' in line:
            for i in range(256): # TODO: ho messo numeri un po' a caso, anche in under val
                x.append(random.randint(2**10, 2**15 - 1)*random.choice([-1, 1]))
                frame_start.append(int(i == 0))
                expected.append(next_expected)
                a_rst_n.append(1)
            next_expected = 1
        if '-- GENERATE silence' in line:
            for i in range(256):
                x.append(0)
                frame_start.append(int(i == 0))
                expected.append(next_expected)
                a_rst_n.append(1)
            next_expected = 0
        if '-- GENERATE overflow' in line:
            for i in range(256):
                x.append(-2**15)
                frame_start.append(int(i == 0))
                expected.append(next_expected)
                a_rst_n.append(1)
            next_expected = 1
        if '-- GENERATE incremental' in line:
            for i in range(256):
                x.append(i)
                frame_start.append(int(i == 0))
                expected.append(next_expected)
                a_rst_n.append(1)
            next_expected = 0
        if '-- GENERATE over off by one' in line:
            frame_start += [1] + [0]*255
            expected += [next_expected]*256
            if 'starting' in line:
                x.append(int((THRESHOLD**0.5)*(2**15))+N)
            x += [int((THRESHOLD**0.5)*(2**15))]*255
            if 'ending' in line:
                x.append(int((THRESHOLD**0.5)*(2**15))+N)
            next_expected = 1
            a_rst_n += [1]*256
        if '-- GENERATE under off by one' in line:
            frame_start += [1] + [0]*255
            expected += [next_expected]*256
            if 'starting' in line:
                x.append(int((THRESHOLD**0.5)*(2**15))-N)
            x += [int((THRESHOLD**0.5)*(2**15))+1]*255
            if 'ending' in line:
                x.append(int((THRESHOLD**0.5)*(2**15))-N)
            next_expected = 0
            a_rst_n += [1]*256
        if '-- GENERATE wait' in line:
            for i in range(10):
                x.append(0)
                frame_start.append(0)
                expected.append(next_expected)
                a_rst_n.append(1)
        if '-- GENERATE reset' in line:
            for i in range(3):
                x.append(0)
                frame_start.append(int(i == 1))
                expected.append(0)
                a_rst_n.append(int(i == 0))
            next_expected = 0
        if '-- GENERATE reset-middle' in line:
            # Start frame and reset in the middle
            NSAMPLES = 100
            for i in range(NSAMPLES):
                x.append(random.randint(2**10, 2**15 - 1)*random.choice([-1, 1]))
                frame_start.append(int(i == 0))
                expected.append(next_expected)
                a_rst_n.append(1)
            # Reset
            for i in range(3):
                x.append(random.randint(2**10, 2**15 - 1)*random.choice([-1, 1]))
                frame_start.append(0)
                expected.append(0)
                a_rst_n.append(int(i == 0))
            next_expected = 0
        if '-- GENERATE signals' in line:
            signals()

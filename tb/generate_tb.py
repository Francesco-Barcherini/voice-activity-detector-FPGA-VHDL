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

def signals():
    output.write("""
  process (clk)
    variable count: integer := 0;
  begin
    if rising_edge(clk) then
      case count is
""")
    for i in range (len(x)):
        output.write(f"        when {i} =>\n")
# write x in 2's complement on 16 bits
        output.write(f"          x <= std_logic_vector(to_signed({x[i]}, 16));\n")
        output.write(f"          frame_start <= '{'1' if frame_start[i] else '0'}';\n")
        output.write(f"          expected_output <= '{expected[i]}';\n")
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
            next_expected = 0
        if '-- GENERATE over val' in line:
            for i in range(256): # TODO: ho messo numeri un po' a caso, anche in under val
                x.append(random.randint(2**10, 2**15 - 1)*random.choice([-1, 1]))
                frame_start.append(int(i == 0))
                expected.append(next_expected)
            next_expected = 1
        if '-- GENERATE silence' in line:
            for i in range(256):
                x.append(0)
                frame_start.append(int(i == 0))
                expected.append(next_expected)
            next_expected = 0
        if '-- GENERATE overflow' in line:
            for i in range(256):
                x.append(-2**15)
                frame_start.append(int(i == 0))
                expected.append(next_expected)
            next_expected = 1
        if '-- GENERATE incremental' in line:
            for i in range(256):
                x.append(i)
                frame_start.append(int(i == 0))
                expected.append(next_expected)
            next_expected = 0
        if '-- GENERATE over off by one starting' in line:
            x.append(int(SUM_THRESHOLD / 255)+1)
            frame_start.append(1)
            expected.append(next_expected)
            x.append(2**15 - 1);
            frame_start.append(0)
            expected.append(next_expected)
            for i in range(254):
                x.append(int(SUM_THRESHOLD / 255)+1)
                frame_start.append(0)
                expected.append(next_expected)
            next_expected = 1
            print(SUM_THRESHOLD)
            print(sum(x[-256:]))
            print(int(SUM_THRESHOLD / 255)*255 + 2**15 - 1)
        if '-- GENERATE wait' in line:
            for i in range(10):
                x.append(0)
                frame_start.append(0)
                expected.append(next_expected)
        if '-- GENERATE signals' in line:
            signals()

import sys
import random
import wave

# Import the matplotlib library
import matplotlib.pyplot as plt

# Constants
N = 256
THRESHOLD = 0.05
INPUT_THRESHOLD = int((THRESHOLD**0.5)*(2**15))

# Arrays for the input signals
x = []
frame_start = []
a_rst_n = []

# Arrays for the expected output signals
# The output is delayed by two clock cycle (one for the input regiters and one for the output register)
expected = [0, 0]
next_expected = 0


line = input("Enter the line: ")
# Generate random input
if '-- GENERATE random' in line:
    sum_x = 0
    for i in range(256):
        r = random.randint(-2**15, 2**15 - 1)
        x.append(r)
        frame_start.append(int(i == 0))
        expected.append(next_expected)
        a_rst_n.append(1)
        sum_x += r**2
    next_expected = int(sum_x >= THRESHOLD * N * 2**15)

# Generate input signals that are always below the threshold
if '-- GENERATE under val' in line:
    for i in range(256):
        x.append(random.randint(-INPUT_THRESHOLD, INPUT_THRESHOLD))
        frame_start.append(int(i == 0))
        expected.append(next_expected)
        a_rst_n.append(1)
    next_expected = 0

# Generate input signals that are always above the threshold
if '-- GENERATE over val' in line:
    for i in range(256):
        x.append(random.randint(INPUT_THRESHOLD+1, 2**15 - 1)*random.choice([-1, 1]))
        frame_start.append(int(i == 0))
        expected.append(next_expected)
        a_rst_n.append(1)
    next_expected = 1

# Generate input signals that are always zero
if '-- GENERATE silence' in line:
    for i in range(256):
        x.append(0)
        frame_start.append(int(i == 0))
        expected.append(next_expected)
        a_rst_n.append(1)
    next_expected = 0

# Generate input signals that are always -1 to test overflows
if '-- GENERATE overflow' in line:
    for i in range(256):
        x.append(-2**15)
        frame_start.append(int(i == 0))
        expected.append(next_expected)
        a_rst_n.append(1)
    next_expected = 1

# Generate input signals that are a bit below the threshold except for
# the first (or last) that is a bit above the threshold (enough to trigger the output to 1)
if '-- GENERATE over off by one' in line:
    frame_start += [1] + [0]*255
    expected += [next_expected]*256
    if 'starting' in line:
        x.append(INPUT_THRESHOLD+N)
    x += [INPUT_THRESHOLD]*255
    if 'ending' in line:
        x.append(INPUT_THRESHOLD+N)
    next_expected = 1
    a_rst_n += [1]*256

# Generate input signals that are a bit above the threshold except for
# the first (or last) that is a bit below the threshold (enough to trigger the output to 0)
if '-- GENERATE under off by one' in line:
    frame_start += [1] + [0]*255
    expected += [next_expected]*256
    if 'starting' in line:
        x.append(INPUT_THRESHOLD-N)
    x += [INPUT_THRESHOLD+1]*255
    if 'ending' in line:
        x.append(INPUT_THRESHOLD-N)
    next_expected = 0
    a_rst_n += [1]*256

# Create 10 clock cycles of wait without data nor frame start
if '-- GENERATE wait' in line:
    for i in range(10):
        x.append(0)
        frame_start.append(0)
        expected.append(next_expected)
        a_rst_n.append(1)

# Test behavior when the reset is active
if '-- GENERATE reset' in line:
    # Add some samples if the reset is requested in the middle of the frame
    if 'middle' in line:
        NSAMPLES = 100
        for i in range(NSAMPLES):
            x.append(random.randint(-2**15, 2**15 - 1)*random.choice([-1, 1]))
            frame_start.append(int(i == 1))
            expected.append(next_expected)
            a_rst_n.append(1)
    # Reset the DUT for the duration of 3 clock cycles
    for i in range(3):
        x.append(0)
        # Trigger a frame start if requested
        frame_start.append(int(i == 0) if 'start' in line else 0)
        expected.append(0)
        a_rst_n.append(0)



# Generate input from a wave file
if '-- GENERATE wave' in line:
    w = wave.open(line.replace('-- GENERATE wave', '').strip(), 'rb')
    for i in range(w.getnframes()):
        x.append(int.from_bytes(w.readframes(1), 'little', signed=True))
        frame_start.append(int(i == 0))
        a_rst_n.append(1)
    w.close()

    # Get an integer number of frames
    x = x[:len(x)//256*256]

    # Amplify and normalize the signal to the range [-1, 1]
    m = max([abs(i) for i in x])
    A = 2.5
    x = [A*i*(2**15)/m for i in x]
    for i in range(len(x)):
        if x[i] > 2**15-1:
            x[i] = 2**15-1
        if x[i] < -2**15:
            x[i] = -2**15
    
    for j in range(0, len(x), 256):
        expected += [next_expected]*256
        sum_x = sum([(x[j+i]/(2**15))**2 for i in range(256)])
        next_expected = int(sum_x >= THRESHOLD * 256)

for i in range(len(x)):
    # divide by 2**15 to plot the signal in the range [-1, 1]
    x[i] /= 2**15

# remove space in plot
plt.tight_layout()

print(len(x))
print(len(expected))

line = line.replace('-- GENERATE ', '')
print(line)
# plot x as bar plot, one for each value of array
# remove spacing between bars
plt.bar(range(len(x)), x, width=0.8, align='edge')
plt.plot(range(len(expected)), expected, 'r')
plt.title(line)
# force y axis to be in the range [-1, 1]
# plt.ylim(-1, 1)
plt.xlabel('Sample number n')
plt.ylabel('Value x[n]')
plt.savefig('/tmp/audio_sample.pdf', dpi=600)
plt.show()



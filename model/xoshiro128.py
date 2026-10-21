import numpy as np

def rotl(x,n):
    return np.uint32((x<<n) | (x>>(32-n)))

def next(s):
    result = np.uint32(rotl(s[1] * 5, 7) * 9)

    t = np.uint32(s[1] << 9)

    s[2] ^= s[0]
    s[3] ^= s[1]
    s[1] ^= s[2]
    s[0] ^= s[3]

    s[2] ^= t

    s[3] = rotl(s[3], 11)

    return result

def printformat(val):
    print(f"Decimale: {val}")
    print(f"Hex:      0x{val:08X}")
    print("Nuovo stato s:")
    for i, x in enumerate(s):
        print(f"  s[{i}] = 0x{x:08X}")

s = np.array([0x00000001,0x00000002,0x00000003,0x00000004],dtype=np.uint32)
for i in range(0,3):
    val = next(s)
    printformat(val)



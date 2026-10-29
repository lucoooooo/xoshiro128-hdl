import numpy as np

# util functions

def rotl(x,n):
    return np.uint32((x<<n) | (x>>(32-n)))

def next(s):  # XOSHIRO128**
    result = np.uint32(rotl(s[1] * 5, 7) * 9)

    t = np.uint32(s[1] << 9)

    s[2] ^= s[0]
    s[3] ^= s[1]
    s[1] ^= s[2]
    s[0] ^= s[3]

    s[2] ^= t

    s[3] = rotl(s[3], 11)

    return result

def printformat(val, s, verbose = 0,i = 0):
    print(f"Result {i}:      0x{val:08X}")
    if(verbose):
        print("New internal state s:", end="")
        for i, x in enumerate(s):
            print(f"  s[{i}] = 0x{x:08X}  ",end="")
        print("\n")


# TEST_1 ===> first six outputs from specs

def test_1(verbose):  
    print("-----TEST 1: FIRST SIX OUTPUTS FROM SPECS-----\n")
    s = np.array([0x00000001,0x00000002,0x00000003,0x00000004],dtype=np.uint32)
    for i in range(0,6):
        val = next(s)
        printformat(val,s,verbose,i)


#TEST_5 ===> arithmetic overflow

def test_5(verbose):
    print("\n-----TEST 5: ARITHMETIC OVERFLOW-----\n")
    tv_test_5= [
        "00000001","33333333","00000003","00000004","00000001","33333334","00000003","00000004","00000001","D80B60B6","00000003","00000004","00000001","720B60B6","00000003","00000004","FFFFFFFF","FFFFFFFF","FFFFFFFF","FFFFFFFF","80000000","80000000","80000000","80000000"
    ]

    for i in range(0,24,4):
        seeds = [int(x, 16) for x in tv_test_5[i:i+4]]
        s = np.array(seeds, dtype=np.uint32)
        val = next(s)
        printformat(val,s,verbose, int(i/4))


#TEST_7 ===> several consecutive request

def test_7(verbose): 
    print("\n-----TEST 7: SEVERAL CONSECUTIVE REQUEST-----\n")
    s = np.array([0x9E3779B9,0x4A8F2C1D,0xB3D5E067,0x1F84A6E2],dtype=np.uint32)

    res_values_test7 = [
        "95608e8a", "2479a392", "3ba88007", "0ca66d2e", "9ce0f596",
        "26ac2407", "0b3c1df3", "7dc276f3", "fa74d092", "9113b8de",
        "98d829f2", "76ca7c43", "0043e8d8", "63c29d0a", "b3289b36",
        "d874544d", "8c81b12c", "1018589c", "5cf979c4", "e8202d79",
        "46dfde93", "a0177f93", "643750d8", "3907b12b", "4e28e23c",
        "f2fd02df", "30664529", "2fdf4ea5", "fe397879", "5826f963",
        "c328efbf", "7a258d79", "ed0b50ac", "b13dc1fc", "2e3e5ede",
        "7c519fb2", "e074050d", "7605736f", "d38d0c9e", "41c3dada",
        "5840d004", "29d69027", "783a00a8", "349dfd11", "208c1a87",
        "f744a2a0", "afb36961", "57f0b780", "f96fa508", "c3e861d4"
    ]

    res_test7 = np.array([int(x, 16) for x in res_values_test7], dtype=np.uint32)
    for i in range(0,50):
        val = next(s)
        if(val == res_test7[i]):
            #print(f"\nSame result {i} of HW implementation")
            printformat(val,s,verbose,i)
        else:
            print(f"Result {i} => obtained value: {val} /\\ expected value: {res_test7[i]} \n")

verbose = 0
test_1(verbose)
test_1(verbose)
test_5(verbose)
test_7(verbose)


# Result 0: 95608e8a
# Result 1: 2479a392
# Result 2: 3ba88007
# Result 3: 0ca66d2e
# Result 4: 9ce0f596
# Result 5: 26ac2407
# Result 6: 0b3c1df3
# Result 7: 7dc276f3
# Result 8: fa74d092
# Result 9: 9113b8de
# Result 10: 98d829f2
# Result 11: 76ca7c43
# Result 12: 0043e8d8
# Result 13: 63c29d0a
# Result 14: b3289b36
# Result 15: d874544d
# Result 16: 8c81b12c
# Result 17: 1018589c
# Result 18: 5cf979c4
# Result 19: e8202d79
# Result 20: 46dfde93
# Result 21: a0177f93
# Result 22: 643750d8
# Result 23: 3907b12b
# Result 24: 4e28e23c
# Result 25: f2fd02df
# Result 26: 30664529
# Result 27: 2fdf4ea5
# Result 28: fe397879
# Result 29: 5826f963
# Result 30: c328efbf
# Result 31: 7a258d79
# Result 32: ed0b50ac
# Result 33: b13dc1fc
# Result 34: 2e3e5ede
# Result 35: 7c519fb2
# Result 36: e074050d
# Result 37: 7605736f
# Result 38: d38d0c9e
# Result 39: 41c3dada
# Result 40: 5840d004
# Result 41: 29d69027
# Result 42: 783a00a8
# Result 43: 349dfd11
# Result 44: 208c1a87
# Result 45: f744a2a0
# Result 46: afb36961
# Result 47: 57f0b780
# Result 48: f96fa508
# Result 49: c3e861d4


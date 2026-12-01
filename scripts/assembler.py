#!/bin/python3
import sys

# functions to extract instruction and its arguments 
get_instr = lambda cmd: cmd.strip().split(None)[0]
get_args = lambda cmd: [x.lstrip().rstrip() for x in (cmd.strip().removeprefix(get_instr(cmd))).split(",")]

# get 32 bit binary string
binary = lambda x : bin(x).removeprefix("0b").zfill(32)

# integer to binary string
def get_bin_string(x, bits = 16):
    # x - input integer
    # bits - how many bits to extract from right to left
    x = int(x)
    if x < 0:
        x = ~(-x) + 1
    masked_x = x & ((1 << bits) - 1);
    return binary(masked_x)[32-bits:]

def bin_ADD_AND(instr, args):
    if (instr == 'add'):
        opcode = '0001'
    elif (instr == 'and'):
        opcode = '0101'
    else:
        return

    dr = args[0].removeprefix('r')
    sr1 = args[1].removeprefix('r')
    arg_2 = args[2];

    dr_bits = get_bin_string(dr, bits = 3)
    sr1_bits = get_bin_string(sr1, bits = 3)
    if (arg_2[0] == "#"):
        # immediate value
        imm5_bits = get_bin_string(arg_2[1:], bits = 5)
        return f"{opcode}{dr_bits}{sr1_bits}{'1'}{imm5_bits}"
    else:
        # register value
        sr2 = args[2].removeprefix('r')
        sr2_bits = get_bin_string(sr2, bits = 3)
        return f"{opcode}{dr_bits}{sr1_bits}{'000'}{sr2_bits}"

def bin_JMP_JSRR(instr, args):
    if (instr == 'jmp'):
        opcode = '1100'
    elif (instr == 'jsrr'):
        opcode = '0100'
    else:
        return

    baseR = args[0].removeprefix('r')
    baseR_bits = get_bin_string(baseR, bits = 3)
    return f"{opcode}{'000'}{baseR_bits}{'000000'}"

def bin_BR(instr, args):
    if (instr[:2] != "br"):
        return

    opcode = '0000'
    nzp = instr[2:]
    loc = args[0]
    loc = loc.removeprefix("#")
    pcoffset9 = get_bin_string(loc, bits = 9)
    nzp_bits = ''
    for c in ['n', 'z', 'p']:
        if c in nzp:
            nzp_bits += '1'
        else:
            nzp_bits += '0'

    return f"{opcode}{nzp_bits}{pcoffset9}"

def bin_JSR(instr, args):
    if (instr != "jsr"):
        return

    opcode = '0100'
    loc = args[0]
    loc = loc.removeprefix("#")
    pcoffset11 = get_bin_string(loc, bits = 11)
    return f"{opcode}{'1'}{pcoffset11}"

def bin_LD_LDI_LDR_LEA_ST_STI_STR(instr, args):
    if (instr == "ld"):
        opcode = '0010'
    elif (instr == "ldi"):
        opcode = '1010'
    elif (instr == "ldr"):
        opcode = '0110'
    elif (instr == "lea"):
        opcode = '1110'
    elif (instr == "st"):
        opcode = '0011'
    elif (instr == "sti"):
        opcode = '1011'
    elif (instr == "str"):
        opcode = '0111'
    else:
        return

    dr = args[0].removeprefix("r")
    dr_bits = get_bin_string(dr, bits = 3)

    if (instr == "ldr" or instr == 'str'):
        baser = args[1].removeprefix("r")
        baser_bits = get_bin_string(baser, bits = 3)
        offset6 = args[2].removeprefix("#")
        offset6_bits = get_bin_string(offset6, bits = 6)
        return f"{opcode}{dr_bits}{baser_bits}{offset6_bits}"
    else:
        loc = args[1].removeprefix("#")
        pcoffset9 = get_bin_string(loc, bits = 9)
        return f"{opcode}{dr_bits}{pcoffset9}"

def bin_NOT(instr, args):
    if (instr != 'not'):
        return
    opcode = '1001'
    dr = args[0].removeprefix("r")
    sr = args[1].removeprefix("r")
    dr_bits = get_bin_string(dr, bits = 3)
    sr_bits = get_bin_string(sr, bits = 3)
    return f"{opcode}{dr_bits}{sr_bits}{'111111'}"

def bin_RET_RTI(instr, args):
    if (instr == 'ret'):
        opcode = '1100'
        suffix = '000111000000'
        return f"{opcode}{suffix}"
    elif (instr == 'rti'):
        opcode = '1000'
        suffix = '000000000000'
        return f"{opcode}{suffix}"
    else:
        return

instr_map = {
        'add'   :   bin_ADD_AND,
        'and'   :   bin_ADD_AND,
        'br'    :   bin_BR,
        'jmp'   :   bin_JMP_JSRR,
        'jsr'   :   bin_JSR,
        'jsrr'  :   bin_JMP_JSRR,
        'ld'    :   bin_LD_LDI_LDR_LEA_ST_STI_STR,
        'ldi'   :   bin_LD_LDI_LDR_LEA_ST_STI_STR,
        'ldr'   :   bin_LD_LDI_LDR_LEA_ST_STI_STR,
        'lea'   :   bin_LD_LDI_LDR_LEA_ST_STI_STR,
        'not'   :   bin_NOT,
        'ret'   :   bin_RET_RTI,
        'rti'   :   bin_RET_RTI,
        'st'    :   bin_LD_LDI_LDR_LEA_ST_STI_STR,
        'sti'   :   bin_LD_LDI_LDR_LEA_ST_STI_STR,
        'str'   :   bin_LD_LDI_LDR_LEA_ST_STI_STR,
    }

def machine_code(cmd):
    instr = get_instr(cmd)
    args = get_args(cmd)
    instr_ = instr if instr[:2] != 'br' else 'br'
    return instr_map[instr_](instr, args)

if __name__ == "__main__":
    if len(sys.argv) > 1:
        file_name = sys.argv[1]
        instructions = []
        with open(file_name, "r") as file:
            instructions = file.readlines()

        for cmd in instructions:
            print(machine_code(cmd.strip()))



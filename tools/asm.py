"""A tiny assembler for the GPU of "GPU Design in 3D".  Free to use (MIT).
   python asm.py program.asm program.hex"""
import re, sys
OPS = dict(NOP=0, ADD=1, SUB=2, MUL=3, CMP=4, BR=5, LDI=6, LD=7, ST=8, IF=9, ELSE=9, END=9, HALT=15)
COND = dict(LT=1, EQ=2, LE=3, GT=4, NE=5, GE=6, ALL=7)      # bits: greater, equal, less


def assemble(text):
    """-> list of (address, source line, 16-bit code)"""
    lines, labels = [], {}
    for raw in text.splitlines():
        s = raw.split(';')[0].strip()
        while ':' in s:
            name, s = [q.strip() for q in s.split(':', 1)]
            labels[name.upper()] = len(lines)
        if s:
            lines.append(s)

    def reg(q):
        m = re.fullmatch(r'\[?R(\d+)\]?', q)
        if not m or int(m.group(1)) > 15:
            raise SystemExit('not a register: ' + q)
        return int(m.group(1))

    def num(q):
        v = labels[q] if q in labels else int(q, 0)
        if not -128 <= v <= 255:
            raise SystemExit('number does not fit in 8 bits: ' + q)
        return v & 255
    out = []
    for n, s in enumerate(lines):
        op, *rest = s.upper().replace(',', ' ').split()
        if op not in OPS:
            raise SystemExit('unknown instruction: ' + s)
        a = b = c = 0
        if op in ('ADD', 'SUB', 'MUL'):
            a, b, c = map(reg, rest)
        elif op in ('CMP', 'ST'):
            b, c = map(reg, rest)
        elif op == 'LD':
            a, b = map(reg, rest)
        elif op == 'LDI':
            a, v = reg(rest[0]), num(rest[1]); b, c = v >> 4, v & 15
        elif op == 'BR':
            a, v = COND[rest[0]], num(rest[1]); b, c = v >> 4, v & 15
        elif op in ('IF', 'ELSE', 'END'):
            a, b = dict(IF=0, ELSE=1, END=2)[op], COND[rest[0]] if op == 'IF' else 0
        out.append((n, s, OPS[op] << 12 | a << 8 | b << 4 | c))
    return out


if __name__ == '__main__':
    code = assemble(open(sys.argv[1]).read())
    open(sys.argv[2], 'w').write(''.join('%04x\n' % c for _n, _s, c in code))
    for n, s, c in code:
        print('%3d  %04x  %s' % (n, c, s))

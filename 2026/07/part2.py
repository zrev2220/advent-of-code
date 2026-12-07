import re
import z3

s = z3.Solver()
try:
    while True:
        line = input().strip()
        if match := re.fullmatch(r"(\w+) is at (\d+),(\d+)", line):
            node, xstr, ystr = match.groups()
            x, y = map(int, (xstr, ystr))
            NodeX = z3.Real(f"{node}_x")
            NodeY = z3.Real(f"{node}_y")
            s.add(NodeX == x)
            s.add(NodeY == y)
        elif match := re.fullmatch(r"(\w+) is \+?(-?\d+),\+?(-?\d+) from (\w+)", line):
            node, dxstr, dystr, other = match.groups()
            dx, dy = map(int, (dxstr, dystr))
            NodeX = z3.Real(f"{node}_x")
            NodeY = z3.Real(f"{node}_y")
            OtherX = z3.Real(f"{other}_x")
            OtherY = z3.Real(f"{other}_y")
            s.add(NodeX == OtherX + dx)
            s.add(NodeY == OtherY + dy)
        elif match := re.fullmatch(r"^(\w+) is between (\w+) and (\w+)$", line):
            node, a, b = match.groups()
            NodeX = z3.Real(f"{node}_x")
            NodeY = z3.Real(f"{node}_y")
            AX = z3.Real(f"{a}_x")
            AY = z3.Real(f"{a}_y")
            BX = z3.Real(f"{b}_x")
            BY = z3.Real(f"{b}_y")
            s.add(NodeX == (AX + BX) / 2)
            s.add(NodeY == (AY + BY) / 2)
        else:
            raise Exception(f"No supported pattern for: {line}")
except EOFError:
    pass

XX = z3.Real("X_x")
XY = z3.Real("X_y")
s.check() == z3.sat
model = s.model()
print(f"{model[XX]},{model[XY]}")

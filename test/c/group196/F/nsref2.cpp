struct R { int &r; const int c; }; int gi = 4; R mk() { return R{gi, 3}; } auto o = mk(); R p = mk(); R q = R{gi, 5}; const auto s = R{gi, 6}; int main() { return o.r + p.c + q.c + s.c; }

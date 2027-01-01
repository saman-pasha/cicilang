extern "C" int printf(const char *, ...);
enum E : char { A = 1 }; namespace n { enum E : short { A = 2, D }; int f() { enum E : long { A = 3 }; E e = A; return e * 100 + n::A * 10 + ::A + sizeof(e) + sizeof(n::E) + sizeof(::E); } namespace m { int g() { enum { D = 50 }; return D + A + n::D; } } }
int h() { using namespace n; int r = D; { enum { D = 70 }; r += D; } return r + D; } int k() { using n::D; enum E : int { X = 1, Y }; E e = Y; return e + D; }
int tr(int n) { try { enum { n = 5 }; if (n > 4) throw (int)n; } catch (int n) { enum { k = 3 }; return n * k; } return 0; } int t2(int n) { try { enum { m = 5 }; if (n < 4) throw 4; return m; } catch (int k) { enum { m = 3 }; return k + m; } }
int g() { static int c; enum St { On = 1, Off }; St s = On; if (c++) s = Off; { St s = Off; c += s; } return s * 10 + c; } int g2() { enum St { Off, On }; St s = On; return s * 10 + Off; }
int ds() { struct R { int q; } r = {2}; enum { q = 4 }; R t{q}; auto [x] = r; return t.q * 10 + r.q + x; }
int ob() { enum { A = 4, C } x = A, y = C; enum { D = A + 10 }; int r = x * 100 + y * 10 + D; { enum { A = 6 } x = A; r += x; } switch (x) { case A: r += 1000; break; case C: r = 0; } return r + A; }
int main() { printf("%d %d %d %d %d %d %d\n", n::f(), n::m::g(), h(), k(), tr(1), t2(1), t2(9)); printf("%d %d %d %d %d\n", g(), g(), g2(), ds(), ob()); }

extern "C" int printf(const char *, ...);
int o = 1; int &gr = o; namespace n { int p = 5; int &r = p; const int &cr = p; } int &&rv = 4 + 0; struct S { static int &sr; int m; }; int &S::sr = o;
int main() { decltype(::gr) b = ::o; b = 9; decltype(gr) b2 = ::o; b2++; decltype(n::r) c = n::p; c = 8; decltype((::o)) d = o; d++; decltype((n::p)) e = n::p; e++; decltype(::rv) f = 5 + 1; f++; decltype(n::cr) g = o; decltype(::n::r) h = o; h += 100;
  decltype(S::sr) i = n::p; i += 50; decltype(auto) j = ::gr; j++; decltype(::o) k = o; k = 77; printf("%d %d %d %d\n", o, n::p, f, g); }

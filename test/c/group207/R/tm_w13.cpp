extern "C" int printf(const char *, ...);
struct B1 { }; struct K1 { void m1(int);
 void m1(B1);
 void m1(B1) const;
 void w1(B1);
 void w1(int); };
int go1() { const K1 c1;
 c1.m1(1);
 c1.w1(1);
 c1.w1(1.5);
}
int main() { return 0; }

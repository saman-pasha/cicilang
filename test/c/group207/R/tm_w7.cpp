extern "C" int printf(const char *, ...);
struct B1 { }; struct K1 { static int f1(const B1 &, int);
 static int f1(unsigned char, int *);
 static int f1(int, int *, int = 0);
 int h1(B1, int);
 static int h1(int, int *);
 int h1(char, B1) const;
 static int k1(int, int *);
 int k1(B1, int);
 int m1(B1, int);
 int m1(int, B1);
 int m1(int, B1) const;
 static int m1(B1, B1); };
int go1() { K1 q1; const K1 c1;
 K1::f1(2.5, 1);
 q1.h1(1, 1);
 q1.k1(1, 1);
 c1.k1(1, 1);
 c1.h1(1, 1);
 c1.m1(1, 1);
 q1.m1(1, 1);
}
struct B2 { }; struct K2 { static int f2(const B2 &, int);
 static int f2(unsigned char, int *);
 static int f2(int, int *); };
int go2() { 
 K2::f2(2.5, 1);
}
struct B3 { }; struct K3 { static int f3(const B3 &, int);
 static int f3(unsigned char, int *); };
int go3() { 
 K3::f3(2.5, 1);
}
struct B4 { }; struct K4 { static int f4(const B4 &, int);
 static int f4(unsigned char, int *);
 int h4(int); };
int go4() { K4 q4;
 K4::f4(2.5, 1);
}
struct B5 { }; struct K5 { void m5(int);
 void m5(B5);
 void m5(B5) const; };
int go5() { const K5 c5;
 c5.m5(1);
}
int main() { return 0; }

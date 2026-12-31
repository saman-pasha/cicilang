#include <compare>
extern "C" int printf(const char *, ...);
int g1() { return 1; } int go1() { int *p1 = (g1(), nullptr); return p1 == nullptr; }
decltype(nullptr) g2() { return nullptr; } int go2() { int *p2 = g2(); return p2 == nullptr; }
int *g3() { return nullptr; } int go3() { int *p3 = nullptr; p3 = (g3() ? p3 : nullptr); return p3 == nullptr; }
struct N4{ template<class T4> operator T4*()const{return nullptr;} };
int go4(){ N4 p4; int*q4=p4; int a4[2]; const char *s4 = "a"; return (q4==p4) + (p4 == q4) * 2 + (p4 != q4) * 4 + (a4 == p4) * 8 + (s4 != p4) * 16; }
struct U5{ long v5; U5(long l5):v5(l5){} auto operator<=>(const U5&)const=default; };
int go5(){ U5 a5(3); return (a5<=2) + (a5 > 2) * 2 + (a5 <= U5(2)) * 4 + (a5 == 3) * 8 + (2 < a5) * 16 + (a5 < 4) * 32; }
struct U6{ int v6; U6(int l6):v6(l6){} std::strong_ordering operator<=>(const U6&)const=default; bool operator==(const U6 &) const = default; }; struct W6 { double d6; W6(double x6) : d6(x6) {} auto operator<=>(const W6 &) const = default; };
int go6(){ U6 a6(3); W6 w6(2.5); return (a6<=2) + (a6 > 2L) * 2 + (w6 <= 2) * 4 + (w6 > 2) * 8 + (3 > w6) * 16; }
struct S7{ int v7; S7(int x7):v7(x7){} };
S7 f7(int b7){return b7==0?throw 1:S7(b7);}
int go7(){ return f7(5).v7; }
struct S8{ int v8; S8(int x8):v8(x8){} };
S8 f8(int b8){return b8 ? S8(b8) : throw 1;}
int go8(){ return f8(5).v8; }
struct S9{ int v9; S9(int x9):v9(x9){} };
S9 f9(int b9){ S9 s9(b9); return b9 ? s9 : throw 1;}
int go9(){ return f9(5).v9; }
struct S10{ int v10; };
S10 f10(int b10){ return b10 ? S10{b10} : throw 1;}
int go10(){ return f10(5).v10; }
template<class T11> struct S11{ T11 v11; S11(T11 x11):v11(x11){} template<class U11> explicit(sizeof(U11)>sizeof(T11)) S11(S11<U11> o11):v11((T11)o11.v11){} };
int g11(S11<short>){return 3;} int g11(...){return 4;}
int go11(){ S11<int> x11(3); return g11(x11); }
template<class T12> struct S12{ T12 v12; S12(T12 x12):v12(x12){} template<class U12> explicit(sizeof(U12)>sizeof(T12)) S12(S12<U12> o12):v12((T12)o12.v12){} };
int g12(S12<short>){return 3;} int g12(int){return 4;}
int go12(){ S12<char> x12('a'); return g12(x12); }
template<class T13> struct S13{ T13 v13; S13(T13 x13):v13(x13){} template<class U13> explicit S13(S13<U13> o13):v13((T13)o13.v13){} };
int g13(S13<short>){return 3;} int g13(...){return 4;}
int go13(){ S13<int> x13(3); return g13(x13); }
struct Q14 { int z14; }; struct S14{ int v14; S14(int x14):v14(x14){} explicit S14(Q14 q14) : v14(q14.z14) {} };
int g14(S14){return 3;} int g14(...){return 4;}
int go14(){ Q14 q14{3}; return g14(q14); }
struct W15{int k15;}; int operator+(W15,W15){return 1;}
int go15(){ int operator+(W15,int); return W15{1}+W15{2}; }
int operator+(W15,int k15){return k15;}
struct W16{int k16;}; int operator+(W16,W16){return 1;}
int go16(){ int operator+(W16,int); return W16{1}+3; }
int operator+(W16,int k16){return k16;}
struct W17{int k17;}; int f17(W17,W17){return 1;}
int go17(){ int f17(W17,int); return f17(W17{1}, 3); }
int f17(W17,int k17){return k17;}
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
  printf(" = %d\n", go8());
  printf(" = %d\n", go9());
  printf(" = %d\n", go10());
  printf(" = %d\n", go11());
  printf(" = %d\n", go12());
  printf(" = %d\n", go13());
  printf(" = %d\n", go14());
  printf(" = %d\n", go15());
  printf(" = %d\n", go16());
  printf(" = %d\n", go17());
}

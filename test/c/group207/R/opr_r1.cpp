extern "C" int printf(const char *, ...);
struct S1{int n1;}; S1 operator+(S1 a1,const char*s1){return {a1.n1+s1[0]};}
int go1(){ S1 x1{1}; auto r1=x1+"a"; const auto q1=x1+"b"; auto &&z1=x1+"c"; return r1.n1 + q1.n1 + z1.n1; }
struct G2{int v2;}; struct M2{}; G2 operator<(M2,M2){return {7};} G2 operator!(M2) { return {8}; } G2 operator&&(M2, int) { return {9}; }
int go2(){ auto g2=M2{}<M2{}; M2 m2; auto h2 = !m2; auto k2 = m2 && 3; return g2.v2 + h2.v2 + k2.v2; }
struct S3{int k3; double operator+=(int){return 3.5;} long operator=(char){return 5;} S3 operator++() { return {9}; } short operator--(int) { return 4; } };
int go3(){ S3 a3{1}; auto i3=(a3+=2); auto j3 = (a3 = 'c'); auto l3 = ++a3; auto m3 = a3--; return (int)(i3*2) + sizeof(j3) + l3.k3 + sizeof(m3); }
struct M4{int v4;}; M4 operator,(M4,int b4){return {b4};} M4 operator&(M4){return {7};}
int go4(){ M4 a4{1}; auto g4=(a4,3); auto h4=&a4; return g4.v4 + h4.v4; }
enum E5 { A5 = 1, B5 = 2 }; struct F5 { int z5; }; F5 operator|(E5 a5, E5 b5) { return {(int)a5 * 10 + (int)b5}; } enum class C5 { X5 = 3 }; int *operator+(C5, int k5) { static int n5; n5 = k5; return &n5; }
int go5(){ auto f5 = A5 | B5; auto p5 = C5::X5 + 4; auto q5 = A5 + 1; return f5.z5 + *p5 + sizeof(q5) + q5; }
struct M6{int v6; int *operator->() { return &v6; } int &operator*() { return v6; } M6 operator[](int i6) { return {i6}; } M6 operator-() const { return {-v6}; } };
int go6(){ M6 a6{5}; auto g6=*a6; auto &h6=*a6; h6 = 6; auto k6=a6[3]; auto n6 = -a6; const M6 &c6 = a6; auto o6 = -c6; return g6 + a6.v6 + k6.v6 + n6.v6 + o6.v6; }
struct M7{int v7;}; bool operator==(M7 a7, M7 b7) { return a7.v7 == b7.v7; } int go7(){ M7 a7{5}, b7{5}; auto e7 = a7 == b7; auto c7 = true ? a7 : b7; auto d7 = a7; auto p7 = &d7; return e7 + c7.v7 + d7.v7 + p7->v7; }
struct A8{ operator int()const{return 0;} explicit operator bool()const{return true;} };
int go8(){ A8 a8; bool r8=a8&&true; bool s8 = false || a8; bool t8 = !a8; int u8 = a8 ? 1 : 2; int v8 = 0; if (a8) v8 = 1; while (a8) { v8 += 2; break; } return r8 + s8 * 10 + t8 * 100 + u8 * 1000 + v8 * 10000 - 10000; }
struct A9{ operator int()const{return 5;} operator bool() const {return false;} };
int go9(){ A9 a9; bool r9=a9&&true; bool s9 = false || a9; bool t9 = !a9; int u9 = a9 ? 1 : 2; bool b9 = a9; bool c9(a9); int i9 = a9; return r9 + s9 * 10 + t9 * 100 + u9 * 1000 + b9 + c9 + i9; }
struct A10{ operator int()const{return 0;} explicit operator bool()const{return true;} };
int go10(){ A10 a10; bool r10=a10&&true; return r10; }
struct A11{ operator int()const{return 0;} explicit operator bool()const{return true;} };
int go11(){ A11 a11; bool r11=false||a11; return r11; }
struct A12{ operator int()const{return 0;} explicit operator bool()const{return true;} };
int go12(){ A12 a12; bool r12=!a12; return r12; }
struct A13{ operator int()const{return 0;} explicit operator bool()const{return true;} };
int go13(){ A13 a13; return a13 ? 1 : 2; }
struct A14{ operator int()const{return 0;} explicit operator bool()const{return true;} };
int go14(){ A14 a14; if (a14) return 1; return 2; }
struct A15{ explicit operator bool()const{return true;} operator int()const{return 0;} };
int go15(){ A15 a15; bool r15=a15&&true; bool s15 = !a15; return r15 + s15 * 2 + (a15 ? 4 : 8) + bool(a15) * 16; }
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
}

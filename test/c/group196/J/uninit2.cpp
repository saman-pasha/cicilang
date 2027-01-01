// an object that nothing initializes and must be, and its uses (1.6.214)
struct S_1 { int a_1; }; void f_1() { const S_1 c_1;
 c_1.a_1 = 1;
 const int x_1;
 x_1 = 2;
 int &r_1;
 r_1 = 3;
 r_1 = "a"; }
class K_2 { public: K_2(int); int m_2; const int k_2; }; void f_2() { K_2 k_2;
 k_2.m_2 = "a";
 k_2.zz;
 K_2 a_2[2];
 a_2[0].m_2 = "b";
 k_2.k_2 = 1;
 k_2.zy; }
struct Ab { virtual void v_3() = 0; int m_3; }; void f_3() { Ab a_3;
 a_3.m_3 = "a";
 a_3.zz = 1; }
struct S_4 { int a_4; const int k_4; };
const S_4 c_4;
const int x_4;
extern const int y_4;
int &r_4;
class K_4 { K_4(); public: int m_4; } kk;
void f_4() { c_4.a_4 = 1; x_4 = 2; r_4 = "a";
 kk.m_4 = "a"; int z_4 = c_4.k_4; }
struct Kj { Kj(int, int); int m; }; struct Kl { Kl(int); Kl(long); int m; };
void f_5() { Kj k = "a";
 k.zz;
 k.m = "b";
 Kl l = 2.5;
 l.zz; }

// ... beside other errors of its statement, each at its line; a class's friends are no members of it; a static member function called by its bare name
struct A_1 {
 int m_1;
 int h_1();
 struct I_1 {
 int f_1() { return m_1 +
 h_1() + 1 +
 m_1; }
 int g_1() { return h_1() +
 nosuch; } }; };
struct A_2 {
 int m_2;
 int g_2();
 static int f_2() { return m_2 +
 nosuch +
 m_2 +
 g_2(); } };
struct A_3 {
 static int stat();
 static int two(int, int = 3);
 int nst(); };
 int f1_3() { return stat(); }
 int f2_3() { return two(1); }
 int f3_3() { return two(); }
 int f4_3() { return nst(); }
 int f5_3() { return stat(1); }
struct A_4 {
 friend int friendly(int);
 friend class Zeppelin;
 int kappa; };
 int f1_4() { return friendly(1); }
 Zeppelin *zp;
 int f2_4() { return kappalambda; }
template <class T_5> struct V_5 {
 static T_5 make(T_5); };
 int f1_5() { return make(1); }

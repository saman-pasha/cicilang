// a member function's name over a base's object, a using-declaration's overloads, and an operator named with its class after an object (1.6.214)
struct B1_1 { int f1_1; }; struct D1_1 : B1_1 { void f1_1(int); }; struct D2_1 : D1_1 { void k_1() { f1_1 = 3; } };
 void r_1(D1_1 &d_1, D2_1 &e_1) { d_1.f1_1 = 2;
  e_1.f1_1 = 2;
  d_1.f1_1(2); int z_1 = d_1.f1_1 + 1; sizeof(d_1.f1_1); }
struct B1_2 { int operator+(int); void operator()(int); bool operator==(const B1_2 &) const; B1_2 &operator=(int); }; void r_2(B1_2 &d_2, B1_2 *p_2) { d_2.operator+(1); d_2.B1_2::operator+(1); p_2->B1_2::operator()(3); p_2->B1_2::operator=(4); d_2.B1_2::operator==(d_2); }
template <class T_3> struct B1_3 { void h1_3(int); T_3 h2_3(T_3); }; template <class T_3> struct D1_3 : B1_3<T_3> { using B1_3<T_3>::h1_3; void h1_3(const char *); using B1_3<T_3>::h2_3; int h2_3(const char *); void k_3() { h1_3(3); h1_3("a"); h2_3(1); h2_3("a"); } };
 void r_3(D1_3<int> &d_3) { d_3.h1_3(3); d_3.h1_3("a"); d_3.h2_3(1); d_3.h2_3("a"); d_3.k_3(); }
struct B1_4 { int h1_4(int) const; template <class T_4> int h3_4(T_4 *); }; struct M1_4 : B1_4 { }; struct D1_4 : M1_4 { using B1_4::h1_4; int h1_4(const char *) const; using B1_4::h3_4; int h3_4(int); }; struct D3_4 : D1_4 { using D1_4::h1_4; int h1_4(double, double); };
 void r_4(D1_4 &d_4, D3_4 &e_4, int *p_4) { d_4.h1_4(3); d_4.h1_4("a"); e_4.h1_4(1); e_4.h1_4("a"); e_4.h1_4(1.0, 2.0); d_4.h3_4(p_4); d_4.h3_4(1); }

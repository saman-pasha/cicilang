// What those rules take (1.6.214).
struct A_1 { int k_1; A_1() : k_1(3) { } ~A_1(); A_1(int a_1) : k_1{a_1} { } A_1(long); template <class T_1> A_1(T_1 *p_1) : k_1(p_1 ? 1 : 0) { } };
A_1::A_1(long a_1) : k_1(a_1) { }
A_1::~A_1() { }
template <class T_2> struct B_2 { T_2 k_2; B_2(T_2 a_2) : k_2(a_2) { } }; template <class T_2> struct A_2 : B_2<T_2> { A_2(T_2 a_2) : B_2<T_2>(a_2) { } A_2() try : B_2<T_2>(3) { } catch (...) { } }; A_2<int> x_2(3);
template <class... T_3> struct A_3 : T_3... { A_3(T_3... a_3) : T_3(a_3)... { } }; struct P_3 { int k_3; }; A_3<P_3> x_3(P_3{3});
struct A_4 { int k_4 : 3; int f_4(int a_4) { return a_4 ? (a_4) : (k_4); } A_4(int a_4) : k_4(a_4) { } A_4() = default; A_4(char) = delete; };
struct A_5 { int a_5[2]; char s_5[4]; int *p_5; A_5() : a_5{1, 2}, s_5("abc"), p_5() { } A_5(int) : a_5(), s_5{"ab"}, p_5(nullptr) { } A_5(int (&r_5)[2]) : p_5(r_5) { } };
struct A_6 { int k_6; A_6(int, int); A_6(int a_6) : A_6(a_6, 3) { } A_6() : A_6(3) { } };
A_6::A_6(int a_6, int b_6) : k_6(a_6 + b_6) { }
struct V_7 { int a_7; }; struct B_7 : virtual V_7 { }; struct A_7 : B_7 { int k_7; A_7() : V_7(), B_7(), k_7(3) { } };
struct B_8 { virtual void f_8() const; virtual ~B_8(); }; struct A_8 : B_8 { void f_8() const override final { } ~A_8() override { } }; void B_8::f_8() const { } B_8::~B_8() { }
struct B_9 { int k_9; int f_9() { return k_9; } }; struct A_9 : B_9 { int j_9; A_9() : B_9(), j_9(3) { k_9 = 3; } int g_9() { return f_9() + B_9::f_9() + k_9; } };
struct B_10 { int f_10(int) { return 1; } }; struct C_10 { int f_10(char *) { return 2; } }; struct A_10 : B_10, C_10 { using B_10::f_10; using C_10::f_10; int g_10() { return f_10(3) + f_10(nullptr); } };
struct B_11 { int f_11() const { return 1; } int f_11() { return 2; } }; struct A_11 : B_11 { int g_11() const { return f_11() + B_11::f_11(); } int h_11() { return f_11(); } };
struct B_12 { B_12 &operator=(const B_12 &) { return *this; } B_12 &operator=(B_12 &&) { return *this; } }; struct A_12 : B_12 { A_12 &operator=(const A_12 &o_12) { B_12::operator=(o_12); return *this; } }; void f_12(A_12 &a_12, A_12 &b_12) { a_12 = b_12; a_12 = A_12(); }
struct B_13 { static int n_13; static int f_13() { return n_13; } }; int B_13::n_13 = 3; struct A_13 : B_13 { int g_13() { return f_13() + n_13; } static int h_13() { return f_13() + n_13; } }; int k_13 = A_13::f_13() + A_13::n_13 + A_13().g_13();
template <class T_14> struct B_14 { T_14 f_14(T_14 a_14) { return a_14; } }; struct A_14 : B_14<int> { int g_14() { return f_14(3); } int f_14(int a_14, int b_14) { return a_14 + b_14; } }; int k_14 = A_14().f_14(3, 4) + A_14().g_14();
struct B_15 { int f_15(int); }; struct A_15 : B_15 { using B_15::f_15; int f_15(); }; int g_15(A_15 &a_15) { return a_15.f_15(3) + a_15.f_15(); }
struct B_16 { static int f_16(int); }; struct A_16 : B_16 { int g_16() const { return B_16::f_16(3) + f_16(3); } };
struct B_17 { int f_17(int) const; }; struct A_17 : B_17 { int g_17() const { return B_17::f_17(3) + f_17(3); } };
struct B_18 { int f_18(int) const; int f_18(int); }; struct A_18 : B_18 { int g_18() const { return B_18::f_18(3) + f_18(3); } };
template <class T_19> struct B_19 { int f_19(int); }; template <class T_19> struct A_19 : B_19<T_19> { int f_19(); }; int g_19(A_19<int> &a_19) { return a_19.f_19() + a_19.B_19<int>::f_19(3); }
template <class T_20> struct B_20 { int f_20(int); }; template <class T_20> struct A_20 : B_20<T_20> { using B_20<T_20>::f_20; int f_20(); }; int g_20(A_20<int> &a_20) { return a_20.f_20() + a_20.f_20(3); }
struct B_21 { int f_21(int); }; struct A_21 : B_21 { int f_21(); }; int g_21(A_21 &a_21) { return a_21.B_21::f_21(3); }
struct B_22 { B_22 &operator+=(int); int operator[](int); operator int(); }; struct A_22 : B_22 { }; int g_22(A_22 &a_22) { a_22 += 3; return a_22[2] + a_22; }
struct B_23 { int k_23; B_23 &operator=(const B_23 &o_23) { k_23 = o_23.k_23 + 1; return *this; } }; struct A_23 : B_23 { int j_23; }; void g_23(A_23 &a_23, A_23 &b_23) { a_23 = b_23; }
struct B_24 { int k_24; B_24 &operator=(const B_24 &o_24) { k_24 = o_24.k_24 + 1; return *this; } }; struct A_24 : B_24 { }; void g_24(A_24 &a_24, B_24 &b_24) { a_24.B_24::operator=(b_24); }
struct B_25 { B_25 &operator=(int); }; struct A_25 : B_25 { using B_25::operator=; }; void g_25(A_25 &a_25) { a_25 = 3; }
struct B_26 { int k_26; }; struct A_26 : B_26 { int k_26; int f_26() { return k_26 + B_26::k_26; } }; int h_26(A_26 a_26) { return a_26.k_26 + a_26.B_26::k_26; }
struct B_27 { int k_27; }; struct A_27 : private B_27 { using B_27::k_27; void f_27() { k_27 = 3; } }; int h_27(A_27 a_27) { return a_27.k_27; }
struct B_28 { int k_28; B_28 &operator=(const B_28 &o_28); int operator+(int); operator int(); int operator[](int); void operator()(); }; struct A_28 : B_28 { }; int g_28(A_28 &a_28, B_28 &b_28) { return a_28.B_28::operator+(3); }
struct B_29 { int k_29; B_29 &operator=(const B_29 &o_29); int operator+(int); operator int(); int operator[](int); void operator()(); }; struct A_29 : B_29 { }; int g_29(A_29 &a_29, B_29 &b_29) { b_29.operator=(b_29); return a_29.operator+(3); }
struct B_30 { int k_30; B_30 &operator=(const B_30 &o_30); int operator+(int); operator int(); int operator[](int); void operator()(); }; struct A_30 : B_30 { }; int g_30(A_30 *a_30, B_30 &b_30) { return a_30->B_30::operator[](3); }
struct B_31 { int k_31; B_31 &operator=(const B_31 &o_31); int operator+(int); operator int(); int operator[](int); void operator()(); }; struct A_31 : B_31 { int f_31(const A_31 &o_31) { B_31::operator=(o_31); this->B_31::operator=(o_31); return B_31::operator+(3); } };
struct B_32 { int k_32; B_32 &operator=(const B_32 &o_32); int operator+(int); operator int(); int operator[](int); void operator()(); }; struct A_32 : B_32 { }; int g_32(A_32 &a_32, B_32 &b_32) { return a_32.operator int() + a_32.B_32::operator int(); }

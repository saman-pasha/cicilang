extern "C" int printf(const char *, ...);
template <class T1> using X1 = __remove_cv(T1); enum E1 : long { e1 };
typedef X1<int *> Y1; int go1() { }
template <class T2> using X2 = __remove_cvref(T2); enum E2 : long { e2 };
typedef X2<int *> Y2; int go2() { }
template <class T3> using X3 = __remove_reference_t(T3); enum E3 : long { e3 };
typedef X3<int *> Y3; int go3() { }
template <class T4> using X4 = __remove_const(T4); enum E4 : long { e4 };
typedef X4<int *> Y4; int go4() { }
template <class T5> using X5 = __remove_volatile(T5); enum E5 : long { e5 };
typedef X5<int *> Y5; int go5() { }
template <class T6> using X6 = __remove_restrict(T6); enum E6 : long { e6 };
typedef X6<int *> Y6; int go6() { }
template <class T7> using X7 = __remove_pointer(T7); enum E7 : long { e7 };
typedef X7<int *> Y7; int go7() { }
template <class T8> using X8 = __add_pointer(T8); enum E8 : long { e8 };
typedef X8<int *> Y8; int go8() { }
template <class T9> using X9 = __add_lvalue_reference(T9); enum E9 : long { e9 };
typedef X9<int *> Y9; int go9() { }
template <class T10> using X10 = __add_rvalue_reference(T10); enum E10 : long { e10 };
typedef X10<int *> Y10; int go10() { }
template <class T11> using X11 = __decay(T11); enum E11 : long { e11 };
typedef X11<int *> Y11; int go11() { }
template <class T12> using X12 = __make_signed(T12); enum E12 : long { e12 };
typedef X12<int> Y12; int go12() { }
template <class T13> using X13 = __make_unsigned(T13); enum E13 : long { e13 };
typedef X13<int> Y13; int go13() { }
template <class T14> using X14 = __underlying_type(T14); enum E14 : long { e14 };
typedef X14<E14> Y14; int go14() { }
template <class T15> using X15 = __remove_all_extents(T15); enum E15 : long { e15 };
typedef X15<int *> Y15; int go15() { }
template <class T16> using X16 = __remove_extent(T16); enum E16 : long { e16 };
typedef X16<int *> Y16; int go16() { }
int main() { return 0; }

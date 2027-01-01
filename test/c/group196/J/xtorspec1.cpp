// the specifiers of a constructor and of a destructor, and this as a place
struct S_1 { static S_1(); };
struct S_2 { S_2(long) const; };
struct S_3 { S_3(float) override; };
struct S_4 { S_4(float) final; };
struct S_5 { virtual S_5(); int a_5; };
struct S_6 { static ~S_6(); };
struct S_7 { const ~S_7(); };
struct S_8 { ~S_8() const; };
struct S_9 { ~S_9() volatile; };
struct S_10 { ~S_10() &; };
struct S_11 { S_11() &&; };
struct S_12 { ~S_12() = 0; };
struct S_13 { explicit ~S_13(); };
struct S_14 { constexpr S_14() { } inline S_14(int); explicit S_14(char); virtual ~S_14(); S_14(long) noexcept; }; struct T_14 : S_14 { T_14(); ~T_14() override; virtual ~T_14(); };
template <class T_15> struct S_15 { static S_15(); virtual S_15(T_15); ~S_15() const; };
struct S_16 { ~S_16() = 0; };
struct S_17 { int a_17; void f_17() { this = 0; } void g_17() { this++; } void h_17() { &this; } void i_17() const { S_17 **p_17 = &this; } };

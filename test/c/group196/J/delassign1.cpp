// a deleted, a private and an implicitly deleted assignment of a converted value (1.6.214)
struct S_1 { S_1(int); S_1 &operator=(const S_1 &) = delete; }; void f_1(S_1 &s_1) {
 s_1 = 3; }
struct S_2 { S_2(int); S_2 &operator=(const S_2 &) = delete; }; void f_2(S_2 &s_2) {
 s_2 = s_2; }
struct S_3 { S_3(int); S_3 &operator=(const S_3 &) = delete; }; void f_3(S_3 &s_3) {
 s_3 = S_3(3); }
struct S_4 { S_4(int); private: S_4 &operator=(const S_4 &); }; void f_4(S_4 &s_4) {
 s_4 = 3; }
struct S_5 { S_5(int); private: S_5 &operator=(const S_5 &); }; void f_5(S_5 &s_5) {
 s_5 = s_5; }
struct S_6 { S_6(int); const int k_6; }; void f_6(S_6 &s_6) {
 s_6 = 3; }
struct S_7 { explicit S_7(int); }; void f_7(S_7 &s_7) {
 s_7 = 3; }
struct S_8 { S_8(int); S_8(S_8 &&); }; void f_8(S_8 &s_8) {
 s_8 = 3; s_8 = s_8; }
struct S_9 { S_9 &operator+=(int) = delete; S_9 operator-() = delete; int operator[](int) = delete; int operator()(int) = delete; bool operator==(const S_9 &) = delete; S_9 &operator++() = delete; }; void f_9(S_9 &s_9) {
 s_9 += 3;
 -s_9;
 s_9[1];
 s_9(1);
 s_9 == s_9;
 ++s_9; }
struct S_10 { S_10(int); private: S_10 &operator=(const S_10 &); friend void g_10(S_10 &); }; void g_10(S_10 &s_10) {
 s_10 = 3; } void f_10(S_10 &s_10) {
 s_10 = 4; }
struct S_11 { S_11(int); S_11 &operator=(const S_11 &); }; void g_11(S_11 &s_11) {
 s_11 = 3; } struct M_11 { S_11 s_11; M_11(int); }; void f_11(M_11 &m_11) {
 m_11 = 4; }
struct S_12 { S_12(int); S_12 &operator=(const S_12 &) = delete; }; struct M_12 { S_12 s_12; M_12(int); }; void f_12(M_12 &m_12) {
 m_12 = 4; }

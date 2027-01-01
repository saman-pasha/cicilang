// a compound assignment and a step of a record that is const or holds a const member (1.6.214)
struct S_1 { const int k_1; int a_1; } s_1, *q_1; const struct S_1 cs; void f_1(int n_1) { s_1 += 1;
 s_1++;
 -s_1;
 s_1 = s_1; }
struct S_2 { const int k_2; int a_2; } s_2, *q_2; void f_2(int n_2) { s_2 += s_2;
 s_2 -= n_2;
 --s_2;
 q_2[0]++; q_2[1] = s_2; }
struct T_3 { int a_3; } t_3; const struct T_3 ct; void f_3(int n_3) { ct += 1;
 ct++;
 ct = t_3;
 ct += ct; }
const int *cp; int *const pc; void f_4(int n_4) { *cp += "a";
 pc += 1.5;
 pc++; *cp += cp; }

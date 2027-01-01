// a switch's jump past a variable-length array (1.6.214)
void f_1(int n_1) { switch (n_1) { case 1: n_1 = 2; int a_1[n_1]; break; default: ; } }
void f_2(int n_2) { switch (n_2) { case 1: ; int b_2[n_2];
 case 2: ;
 case 3: ; } }
void f_3(int n_3) { switch (n_3) { int d_3[n_3];
 case 3: ; } }
void f_4(int n_4) { switch (n_4) { case 1: { int d_4[n_4]; }
 case 3: ; } }
void f_5(int n_5) { switch (n_5) { case 1: ; int k_5 = 3;
 case 3: n_5 = k_5; } }
void f_6(int n_6) { switch (n_6) { case 1: ; int (*p_6)[n_6];
 case 3: ; } }
void f_7(int n_7) { switch (n_7) { case 1: ; typedef int T_7[n_7];
 case 3: ; } }
void f_8(int n_8) { switch (n_8) { case 1: ; int a_8[n_8]; { case 2: ; }
 default: ; } }
void f_9(int n_9) { switch (n_9) { case 1: ; int a_9[n_9]; switch (n_9) { case 5: ; } } }
void f_10(int n_10) { switch (n_10) { case 1: ; int a_10[n_10], b_10[n_10 + 1];
 case 2: ; } }
void fg(int n) { goto l; int c[n];
 l: ; }
